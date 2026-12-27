import 'package:material_ui/material_ui.dart';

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
    // Leaving the owner side (logging out, switching role) removes them.
    widget.shortcuts.show(on: false, seatsFreeLabel: '', gettingBusyLabel: '', fullLabel: '');
    super.dispose();
  }

  void _onShortcut(String type) {
    final level = StatusShortcuts.levelFor(type);
    if (level == null) return;
    saveWithFeedback(
      context,
      () => state.updateMyRestaurant(
        (r) => r.isOpen ? r.copyWith(countsSeats: false).withLevel(level) : r,
      ),
      failed: context.l10n.statusNotSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.ownerHomeTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.navSettings,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(),
                  body: ListenableBuilder(
                    listenable: state,
                    builder: (context, _) => SettingsView(state: state),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => StaffView(state: state),
      ),
    );
  }
}
