import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/areas.dart';
import '../../domain/cuisines.dart';
import '../../domain/restaurant.dart';
import '../../domain/shop_checks.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';
import '../../text/texts.dart';
import 'hours_editor.dart';

/// Restaurant setup: filled in once, editable from the shop screen.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.state, this.existing});

  final AppState state;
  final Restaurant? existing;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  static const _firstHour = 10;
  static const _lastHour = 23;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _seats;
  late final TextEditingController _phone;
  late final TextEditingController _mapsUrl;
  late final TextEditingController _specialDish;
  late final TextEditingController _address;
  late final TextEditingController _menu;
  late ShopHours _hours;
  late bool _showPhone;
  Uint8List? _permitPhoto;
  Uint8List? _storefrontPhoto;
  late final Set<String> _cuisines;
  late final Set<int> _busyHours;
  GeoPoint? _pin;
  bool _pinIsSample = false;
  bool _locating = false;
  bool _saving = false;
  int _priceLevel = 0;
  late final String _id;
  LocationProblem? _locationProblem;
  bool _showCuisineError = false;
  bool _showPinError = false;
  bool _showPhotoErrors = false;
  final _areaFocus = FocusNode();

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    _name = TextEditingController(text: r?.name ?? '');
    _area = TextEditingController(text: r?.area ?? '');
    _seats = TextEditingController(text: r == null ? '' : '${r.seats}');
    _phone = TextEditingController(text: r?.phone ?? '');
    _mapsUrl = TextEditingController(text: r?.mapsUrl ?? '');
    _specialDish = TextEditingController(text: r?.specialDish ?? '');
    _address = TextEditingController(text: r?.address ?? '');
    _menu = TextEditingController(text: r?.menu ?? '');
    _hours = ShopHours.of(r);
    _showPhone = r?.showPhone ?? false;
    _cuisines = {...?r?.cuisines};
    _busyHours = {...?r?.busyHours};
    _priceLevel = r?.priceLevel ?? 0;
    _id = r?.id ?? widget.state.newShopId();
    if (r != null) _pin = (latitude: r.latitude, longitude: r.longitude);
    _permitPhoto = widget.state.checkPhoto(_id, CheckPhoto.permit);
    _storefrontPhoto = widget.state.checkPhoto(_id, CheckPhoto.storefront);
  }

  /// The pin inside the pasted Google Maps link, if it has one.
  LatLng? get _linkPin =>
      isGoogleMapsLink(_mapsUrl.text) ? coordinatesFromMapsLink(_mapsUrl.text) : null;

  void _useLinkPin() {
    final point = _linkPin;
    if (point == null) return;
    setState(() {
      _pin = point;
      _pinIsSample = false;
      _showPinError = false;
    });
  }

  Future<void> _pickCheckPhoto(CheckPhoto kind) async {
    final bytes = await widget.state.pickPhoto();
    if (bytes == null || !mounted) return;
    setState(() => kind == CheckPhoto.permit ? _permitPhoto = bytes : _storefrontPhoto = bytes);
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _areaFocus.dispose();
    _seats.dispose();
    _phone.dispose();
    _mapsUrl.dispose();
    _specialDish.dispose();
    _address.dispose();
    _menu.dispose();
    super.dispose();
  }

  Future<void> _pinHere() async {
    setState(() {
      _locating = true;
      _locationProblem = null;
    });
    final result = await widget.state.pinHere();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _locationProblem = result.problem;
      if (result.point != null) {
        _pin = result.point;
        _pinIsSample = false;
        _showPinError = false;
      }
    });
  }

  void _useSampleSpot() => setState(() {
    _pin = shibuyaStation;
    _pinIsSample = true;
    _showPinError = false;
  });

  Future<void> _save() async {
    if (_saving) return;
    final wrong = _formKey.currentState!.validateGranularly();
    // Photos sent before may still be loading from the server.
    _permitPhoto ??= widget.state.checkPhoto(_id, CheckPhoto.permit);
    _storefrontPhoto ??= widget.state.checkPhoto(_id, CheckPhoto.storefront);
    final photosOk = _permitPhoto != null && _storefrontPhoto != null;
    setState(() {
      _showCuisineError = _cuisines.isEmpty;
      _showPinError = _pin == null;
      _showPhotoErrors = !photosOk;
    });
    final pin = _pin;
    final hoursOk = _hours.minutes != null;
    if (wrong.isNotEmpty || _cuisines.isEmpty || pin == null || !photosOk || !hoursOk) {
      if (wrong.firstOrNull case final field?) {
        unawaited(
          Scrollable.ensureVisible(
            field.context,
            alignment: 0.2,
            duration: const Duration(milliseconds: 250),
          ),
        );
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.setupMissing)));
      return;
    }

    final base =
        widget.existing ??
        Restaurant(id: _id, name: '', area: '', latitude: pin.latitude, longitude: pin.longitude);
    final updated = base.copyWith(
      name: _name.text.trim(),
      area: _area.text.trim(),
      cuisines: cuisineTags.where(_cuisines.contains).toList(),
      seats: int.parse(_seats.text.trim()),
      busyHours: _busyHours.toList()..sort(),
      priceLevel: _priceLevel,
      latitude: pin.latitude,
      longitude: pin.longitude,
      phone: _phone.text.trim(),
      mapsUrl: compactMapsLink(_mapsUrl.text),
      specialDish: _specialDish.text.trim(),
      address: _address.text.trim(),
      openHours: _hours.minutes,
      closedDays: _hours.closedDays.toList()..sort(),
      menu: _menu.text.trim(),
      showPhone: _showPhone,
    );
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final saved = await saveWithFeedback(
      context,
      () => _saveAll(updated, openedWith: base),
      done: _isNew ? context.l10n.sentForReview : context.l10n.setupSaved,
    );
    if (!mounted) return;
    if (saved) {
      navigator.pop();
    } else {
      setState(() => _saving = false);
    }
  }

  /// The shop first: its photos may only be added once it exists.
  Future<void> _saveAll(Restaurant updated, {required Restaurant openedWith}) async {
    final permit = _permitPhoto;
    final storefront = _storefrontPhoto;
    await widget.state.saveMyRestaurant(updated, openedWith: openedWith);
    final photosSaved =
        (permit == null || await widget.state.setCheckPhoto(_id, CheckPhoto.permit, permit)) &&
        (storefront == null ||
            await widget.state.setCheckPhoto(_id, CheckPhoto.storefront, storefront));
    if (!photosSaved) throw Exception('a photo for the check was not saved');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? context.l10n.setUpRestaurant : context.l10n.editSetup)),
      body: Form(
        key: _formKey,
        // Not a lazy list: that drops fields scrolled out of view, and the form
        // then saves without checking them.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Panel(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _name,
                      maxLength: Restaurant.maxNameLength,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: context.l10n.restaurantName,
                        counterText: '',
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty || containsLink(v ?? '')
                          ? context.l10n.enterName
                          : null,
                    ),
                    const SizedBox(height: Insets.sm),
                    _AreaField(controller: _area, focusNode: _areaFocus),
                    const SizedBox(height: Insets.sm),
                    TextFormField(
                      controller: _seats,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: context.l10n.numberOfSeats),
                      validator: _validateSeats,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Insets.lg),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(context.l10n.verifyPanelTitle),
                    Text(
                      context.l10n.verifyPanelBody,
                      style: TextStyle(color: context.palette.inkMuted, height: 1.35),
                    ),
                    const SizedBox(height: Insets.md),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      maxLength: Restaurant.maxPhoneLength,
                      decoration: InputDecoration(
                        labelText: context.l10n.shopPhone,
                        hintText: '03-1234-5678',
                        counterText: '',
                      ),
                      validator: (v) => isValidPhone(v ?? '') ? null : context.l10n.enterPhone,
                    ),
                    const SizedBox(height: Insets.sm),
                    TextFormField(
                      controller: _mapsUrl,
                      keyboardType: TextInputType.url,
                      maxLength: 2000,
                      decoration: InputDecoration(
                        labelText: context.l10n.mapsLinkLabel,
                        helperText: context.l10n.mapsLinkHint,
                        counterText: '',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final text = (v ?? '').trim();
                        if (text.isEmpty || isGoogleMapsLink(text)) return null;
                        return context.l10n.mapsLinkInvalid;
                      },
                    ),
                    if (_linkPin != null)
                      Padding(
                        padding: const EdgeInsets.only(top: Insets.sm),
                        child: OutlinedButton.icon(
                          onPressed: _useLinkPin,
                          icon: const Icon(Icons.push_pin_rounded),
                          label: Text(context.l10n.useLinkPin),
                        ),
                      )
                    else if (isShortMapsLink(_mapsUrl.text))
                      Padding(
                        padding: const EdgeInsets.only(top: Insets.sm),
                        child: Text(
                          context.l10n.shortLinkNote,
                          style: TextStyle(color: context.palette.inkMuted, fontSize: 13),
                        ),
                      ),
                    const SizedBox(height: Insets.md),
                    _CheckPhotoRow(
                      label: context.l10n.permitPhoto,
                      photo: _permitPhoto,
                      missing: _showPhotoErrors && _permitPhoto == null,
                      onPick: () => _pickCheckPhoto(CheckPhoto.permit),
                    ),
                    const SizedBox(height: Insets.sm),
                    _CheckPhotoRow(
                      label: context.l10n.storefrontPhoto,
                      photo: _storefrontPhoto,
                      missing: _showPhotoErrors && _storefrontPhoto == null,
                      onPick: () => _pickCheckPhoto(CheckPhoto.storefront),
                    ),
                    const SizedBox(height: Insets.sm),
                    Text(
                      context.l10n.checkPhotosPrivate,
                      style: TextStyle(color: context.palette.inkMuted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Insets.lg),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(context.l10n.pricePerPerson),
                    Wrap(
                      spacing: Insets.sm,
                      runSpacing: Insets.sm,
                      children: [
                        for (final level in priceLevels)
                          ChoiceChip(
                            label: Text(
                              '${priceLabel(level)}  ${priceDescription(context.l10n, level)}',
                            ),
                            selected: _priceLevel == level,
                            showCheckmark: false,
                            onSelected: (on) => setState(() => _priceLevel = on ? level : 0),
                          ),
                      ],
                    ),
                    const SizedBox(height: Insets.lg),
                    SectionLabel(context.l10n.whatYouServe),
                    Wrap(
                      spacing: Insets.sm,
                      runSpacing: Insets.sm,
                      children: [
                        for (final tag in cuisineTags)
                          FilterChip(
                            label: Text(cuisineName(context, tag)),
                            selected: _cuisines.contains(tag),
                            showCheckmark: false,
                            onSelected: (on) => setState(() {
                              on ? _cuisines.add(tag) : _cuisines.remove(tag);
                              if (on) _showCuisineError = false;
                            }),
                          ),
                      ],
                    ),
                    if (_showCuisineError) _ErrorText(context.l10n.pickAtLeastOne),
                    const SizedBox(height: Insets.md),
                    TextFormField(
                      controller: _specialDish,
                      maxLength: Restaurant.maxSpecialDishLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: context.l10n.specialDishLabel,
                        hintText: context.l10n.specialDishHint,
                        counterText: '',
                      ),
                      validator: (v) =>
                          containsLink(v ?? '') ? context.l10n.specialDishInvalid : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Insets.lg),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(context.l10n.usuallyBusyAt),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (var h = _firstHour; h <= _lastHour; h++)
                          FilterChip(
                            label: Text('$h:00'),
                            selected: _busyHours.contains(h),
                            showCheckmark: false,
                            onSelected: (on) =>
                                setState(() => on ? _busyHours.add(h) : _busyHours.remove(h)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Insets.lg),
              Panel(child: _customerInfoSection()),
              const SizedBox(height: Insets.lg),
              Panel(child: _locationSection()),
              const SizedBox(height: Insets.xl),
              FilledButton(
                onPressed: _locating || _saving ? null : _save,
                child: Text(_isNew ? context.l10n.saveAndGoLive : context.l10n.saveChanges),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Address, hours, menu and phone: what customers see on the shop's page.
  Widget _customerInfoSection() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.setupCustomerInfo),
        Text(
          l10n.setupCustomerInfoBody,
          style: TextStyle(color: context.palette.inkMuted, height: 1.35),
        ),
        const SizedBox(height: Insets.md),
        TextFormField(
          controller: _address,
          maxLength: Restaurant.maxAddressLength,
          decoration: InputDecoration(
            labelText: l10n.setupAddress,
            hintText: l10n.setupAddressHint,
            counterText: '',
          ),
          validator: (v) => containsLink(v ?? '') ? l10n.setupNoLinks : null,
        ),
        const SizedBox(height: Insets.md),
        HoursEditor(value: _hours, onChanged: (hours) => setState(() => _hours = hours)),
        const SizedBox(height: Insets.md),
        TextFormField(
          controller: _menu,
          minLines: 3,
          maxLines: Restaurant.maxMenuLines,
          maxLength: Restaurant.maxMenuLength,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            labelText: l10n.setupMenu,
            hintText: l10n.setupMenuHint,
            hintMaxLines: 2,
            alignLabelWithHint: true,
          ),
          validator: (v) => _menuProblem(v ?? ''),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.setupShowPhone),
          value: _showPhone,
          onChanged: (on) => setState(() => _showPhone = on),
        ),
      ],
    );
  }

  String? _menuProblem(String text) {
    if (containsLink(text)) return context.l10n.setupNoLinks;
    final lines = text.split('\n').where((line) => line.trim().isNotEmpty).length;
    return lines > Restaurant.maxMenuLines
        ? context.l10n.setupMenuTooLong(Restaurant.maxMenuLines)
        : null;
  }

  String? _validateSeats(String? value) {
    final seats = int.tryParse((value ?? '').trim());
    if (seats == null || seats < 1 || seats > Restaurant.maxSeats) {
      return context.l10n.seatsRange(Restaurant.maxSeats);
    }
    return null;
  }

  /// How far the pin is from the place in the Maps link, when both exist.
  double? get _pinDriftMeters {
    final pin = _pin;
    final linkPin = _linkPin;
    if (pin == null || linkPin == null || _pinIsSample) return null;
    return metersBetween(pin, linkPin);
  }

  Widget _locationSection() {
    final pin = _pin;
    final String status;
    if (pin == null) {
      status = context.l10n.notPinned;
    } else if (_pinIsSample) {
      status = context.l10n.pinnedSample;
    } else {
      status = context.l10n.pinnedAt(
        '${pin.latitude.toStringAsFixed(5)}, ${pin.longitude.toStringAsFixed(5)}',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(context.l10n.location),
        Row(
          children: [
            Icon(
              pin == null ? Icons.location_off_outlined : Icons.location_on_rounded,
              color: pin == null ? context.palette.inkFaint : context.palette.brand,
            ),
            const SizedBox(width: Insets.sm),
            Expanded(child: Text(status, style: const TextStyle(height: 1.35))),
          ],
        ),
        if (_pinDriftMeters case final drift? when drift > maxPinDriftMeters)
          _ErrorText(context.l10n.pinFarFromLink(drift.round())),
        if (_locationProblem != null) _ErrorText(_problemText(context.l10n, _locationProblem!)),
        if (_showPinError) _ErrorText(context.l10n.pinMissing),
        const SizedBox(height: Insets.md),
        OutlinedButton.icon(
          onPressed: _locating ? null : _pinHere,
          icon: _locating
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location_rounded),
          label: Text(pin == null || _pinIsSample ? context.l10n.pinHere : context.l10n.pinAgain),
        ),
        if (_locationProblem == LocationProblem.deniedForever &&
            widget.state.canOpenLocationSettings)
          TextButton(
            onPressed: widget.state.openLocationSettings,
            child: Text(context.l10n.openSettings),
          ),
        if (pin == null && !widget.state.isLive)
          TextButton(onPressed: _useSampleSpot, child: Text(context.l10n.useSampleSpot)),
      ],
    );
  }

  static String _problemText(AppLocalizations l, LocationProblem problem) => switch (problem) {
    LocationProblem.serviceOff => l.locServiceOff,
    LocationProblem.denied => l.locDenied,
    LocationProblem.deniedForever => l.locDeniedForever,
    LocationProblem.unavailable => l.locUnavailable,
  };
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Insets.sm),
      child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13)),
    );
  }
}

/// "Add permit photo" with a small preview once one is picked.
class _CheckPhotoRow extends StatelessWidget {
  const _CheckPhotoRow({
    required this.label,
    required this.photo,
    required this.onPick,
    this.missing = false,
  });

  final String label;
  final Uint8List? photo;
  final VoidCallback onPick;

  /// Shown in red: the shop can't be sent for review without this photo.
  final bool missing;

  @override
  Widget build(BuildContext context) {
    final bytes = photo;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: context.palette.fill,
            borderRadius: const BorderRadius.all(Corners.sm),
            image: bytes == null
                ? null
                : DecorationImage(
                    image: ResizeImage(MemoryImage(bytes), width: 144),
                    fit: BoxFit.cover,
                  ),
          ),
          foregroundDecoration: missing
              ? BoxDecoration(
                  borderRadius: const BorderRadius.all(Corners.sm),
                  border: Border.all(color: Theme.of(context).colorScheme.error, width: 1.5),
                )
              : null,
          child: bytes == null ? Icon(Icons.image_outlined, color: context.palette.inkFaint) : null,
        ),
        const SizedBox(width: Insets.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                missing ? context.l10n.photoRequiredMissing : context.l10n.photoRequired,
                style: TextStyle(
                  fontSize: 12.5,
                  color: missing ? Theme.of(context).colorScheme.error : context.palette.inkFaint,
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: onPick,
          icon: Icon(bytes == null ? Icons.add_a_photo_outlined : Icons.check_circle_rounded),
          label: Text(bytes == null ? context.l10n.addPhoto : context.l10n.changePhoto),
        ),
      ],
    );
  }
}

/// Area text field that suggests known places as the owner types ("ita"
/// offers Itabashi). Any other place can still be typed.
class _AreaField extends StatelessWidget {
  const _AreaField({required this.controller, required this.focusNode});

  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    final japanese = context.isJapanese;
    String nameOf(AreaName a) => japanese ? a.ja : a.en;
    return RawAutocomplete<AreaName>(
      textEditingController: controller,
      focusNode: focusNode,
      displayStringForOption: nameOf,
      optionsBuilder: (value) {
        final options = suggestAreas(value.text);
        // Nothing to suggest once the field already says exactly that place.
        if (options.length == 1 && nameOf(options.single) == value.text.trim()) return const [];
        return options;
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) => TextFormField(
        controller: controller,
        focusNode: focusNode,
        maxLength: Restaurant.maxAreaLength,
        textCapitalization: TextCapitalization.words,
        onFieldSubmitted: (_) => onSubmitted(),
        decoration: InputDecoration(
          labelText: context.l10n.area,
          hintText: context.l10n.areaHint,
          counterText: '',
          suffixIcon: const Icon(Icons.place_outlined),
        ),
        validator: (v) =>
            (v ?? '').trim().isEmpty || containsLink(v ?? '') ? context.l10n.enterArea : null,
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Padding(
          padding: const EdgeInsets.only(top: Insets.xs),
          child: Material(
            elevation: 6,
            color: context.palette.surface,
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.all(Corners.md),
              side: BorderSide(color: context.palette.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280, maxWidth: 360),
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: Insets.xs),
                shrinkWrap: true,
                children: [
                  for (final area in options)
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.place_outlined, color: context.palette.inkMuted),
                      title: Text(
                        nameOf(area),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(japanese ? area.en : area.ja),
                      onTap: () => onSelected(area),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
