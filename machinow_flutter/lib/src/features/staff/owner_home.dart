import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../settings/settings_view.dart';
import 'staff_view.dart';

/// Home for restaurant owners: their shop's live screen, Settings one tap away.
class OwnerHome extends StatelessWidget {
  const OwnerHome({super.key, required this.state});

  final AppState state;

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
