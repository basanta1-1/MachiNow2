import 'package:material_ui/material_ui.dart';

import '../../domain/cuisines.dart';
import '../../domain/restaurant.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Restaurant setup: done once, editable later.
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

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    _name = TextEditingController(text: r?.name ?? '');
    _area = TextEditingController(text: r?.area ?? '');
    _seats = TextEditingController(text: r == null ? '' : '${r.seats}');
    _cuisines = {...?r?.cuisines};
    _busyHours = {...?r?.busyHours};
    _priceLevel = r?.priceLevel ?? 0;
    _id = r?.id ?? AppState.newRestaurantId();
    if (r != null) _pin = (latitude: r.latitude, longitude: r.longitude);
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _seats.dispose();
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
    final formOk = _formKey.currentState!.validate();
    setState(() {
      _showCuisineError = _cuisines.isEmpty;
      _showPinError = _pin == null;
    });
    final pin = _pin;
    if (!formOk || _cuisines.isEmpty || pin == null) return;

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
    );
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    await widget.state.saveMyRestaurant(updated);
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(_isNew ? 'You\'re live on MachiNow' : 'Setup saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'Set up your restaurant' : 'Edit setup')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.xxl),
          children: [
            Panel(
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    maxLength: Restaurant.maxNameLength,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Restaurant name',
                      counterText: '',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Enter your restaurant\'s name' : null,
                  ),
                  const SizedBox(height: Insets.sm),
                  TextFormField(
                    controller: _area,
                    maxLength: Restaurant.maxAreaLength,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Area',
                      hintText: 'e.g. Shibuya',
                      counterText: '',
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the area' : null,
                  ),
                  const SizedBox(height: Insets.sm),
                  TextFormField(
                    controller: _seats,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Number of seats'),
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
                  const SectionLabel('Price per person'),
                  Wrap(
                    spacing: Insets.sm,
                    runSpacing: Insets.sm,
                    children: [
                      for (final MapEntry(key: level, value: description)
                          in priceDescriptions.entries)
                        ChoiceChip(
                          label: Text('${priceLabel(level)}  $description'),
                          selected: _priceLevel == level,
                          showCheckmark: false,
                          onSelected: (on) => setState(() => _priceLevel = on ? level : 0),
                        ),
                    ],
                  ),
                  const SizedBox(height: Insets.lg),
                  const SectionLabel('What you serve'),
                  Wrap(
                    spacing: Insets.sm,
                    runSpacing: Insets.sm,
                    children: [
                      for (final tag in cuisineTags)
                        FilterChip(
                          label: Text(tag),
                          selected: _cuisines.contains(tag),
                          showCheckmark: false,
                          onSelected: (on) => setState(() {
                            on ? _cuisines.add(tag) : _cuisines.remove(tag);
                            if (on) _showCuisineError = false;
                          }),
                        ),
                    ],
                  ),
                  if (_showCuisineError) const _ErrorText('Pick at least one'),
                ],
              ),
            ),
            const SizedBox(height: Insets.lg),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Usually busy at'),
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
            Panel(child: _locationSection()),
            const SizedBox(height: Insets.xl),
            FilledButton(
              onPressed: _locating || _saving ? null : _save,
              child: Text(_isNew ? 'Save and go live' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }

  String? _validateSeats(String? value) {
    final seats = int.tryParse((value ?? '').trim());
    if (seats == null || seats < 1 || seats > Restaurant.maxSeats) {
      return 'Enter a number from 1 to ${Restaurant.maxSeats}';
    }
    return null;
  }

  Widget _locationSection() {
    final pin = _pin;
    final String status;
    if (pin == null) {
      status = 'Not pinned yet. Stand inside your restaurant and tap the button.';
    } else if (_pinIsSample) {
      status = 'Pinned at Shibuya Station (test spot). Customers will see the wrong distance.';
    } else {
      status = 'Pinned at ${pin.latitude.toStringAsFixed(5)}, ${pin.longitude.toStringAsFixed(5)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Location'),
        Row(
          children: [
            Icon(
              pin == null ? Icons.location_off_outlined : Icons.location_on_rounded,
              color: pin == null ? AppColors.inkFaint : AppColors.brand,
            ),
            const SizedBox(width: Insets.sm),
            Expanded(child: Text(status, style: const TextStyle(height: 1.35))),
          ],
        ),
        if (_locationProblem != null) _ErrorText(_problemText(_locationProblem!)),
        if (_showPinError) const _ErrorText('Pin your restaurant so customers can find it'),
        const SizedBox(height: Insets.md),
        OutlinedButton.icon(
          onPressed: _locating ? null : _pinHere,
          icon: _locating
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location_rounded),
          label: Text(
            pin == null || _pinIsSample ? 'Pin at my current location' : 'Pin again here',
          ),
        ),
        if (_locationProblem == LocationProblem.deniedForever)
          TextButton(
            onPressed: widget.state.openLocationSettings,
            child: const Text('Open settings to allow location'),
          ),
        if (pin == null)
          TextButton(
            onPressed: _useSampleSpot,
            child: const Text('Testing? Use Shibuya Station instead'),
          ),
      ],
    );
  }

  static String _problemText(LocationProblem problem) => switch (problem) {
    LocationProblem.serviceOff => 'Location is turned off on this phone. Turn it on and try again.',
    LocationProblem.denied => 'MachiNow needs location permission to pin your restaurant.',
    LocationProblem.deniedForever => 'Location permission is blocked for MachiNow.',
    LocationProblem.unavailable => 'Couldn\'t get a location. Try again near a window.',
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
