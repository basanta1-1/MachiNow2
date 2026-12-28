import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../services/status_shortcuts.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../widgets/actions.dart';
import '../settings/settings_view.dart';
import 'staff_view.dart';

/// Home for restaurant owners: their shop's live screen, Settings one tap away.
///
/// Also puts "Seats free / Getting busy / Full" on the app icon (press and
/// hold it on the home screen), so busy staff can update without opening
/// the shop screen.
class OwnerHome extends StatefulWidget {
  const OwnerHome({super.key, required this.state, this.shortcuts = const StatusShortcuts()});

  final AppState state;
  final StatusShortcuts shortcuts;

  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  AppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    state.addListener(_applyPicked);
    widget.shortcuts.listen(_onShortcut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = context.l10n;
    widget.shortcuts.show(
      on: true,
      seatsFreeLabel: l10n.levelSeatsFree,
      gettingBusyLabel: l10n.levelGettingBusy,
      fullLabel: l10n.levelFull,
    );
  }

  @override
  void dispose() {
    state.removeListener(_applyPicked);
    // Leaving the owner side (logging out, switching role) removes them.
    widget.shortcuts.show(on: false, seatsFreeLabel: '', gettingBusyLabel: '', fullLabel: '');
    super.dispose();
  }

  /// Picked on the app icon and not saved yet. When that started the app, the
  /// shop is still on its way from the server.
  QuickLevel? _picked;
  DateTime _pickedAt = DateTime(0);

  /// Later than this, the pick may no longer be true.
  static const _pickedLasts = Duration(minutes: 2);

  void _onShortcut(String type) {
    _picked = StatusShortcuts.levelFor(type);
    _pickedAt = DateTime.now();
    _applyPicked();
  }

  void _applyPicked() {
    final level = _picked;
    if (level == null || !state.hasLoaded || state.myRestaurant == null) return;
    _picked = null;
    final late = DateTime.now().difference(_pickedAt).abs() > _pickedLasts;
    // Not while the state is telling its listeners.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      late ? _say(context.l10n.statusNotSaved) : _save(level);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _save(QuickLevel level) async {
    final l10n = context.l10n;
    var isOpen = true;
    final saved = await saveWithFeedback(
      context,
      () async => isOpen = await state.setLevelFromShortcut(level),
      failed: l10n.statusNotSaved,
    );
    if (saved && mounted) {
      _say(isOpen ? l10n.shortcutDone(levelLabel(l10n, level)) : l10n.shortcutClosed);
    }
  }

  void _say(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.ownerHomeTitle),
        actions: [SettingsButton(state: state)],
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => StaffView(state: state),
      ),
    );
  }
}
