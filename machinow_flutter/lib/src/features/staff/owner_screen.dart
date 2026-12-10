import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import 'staff_view.dart';

/// The shop side, opened from Settings. Kept out of the main tabs so
/// customers don't wander into it; real owner accounts come with Firebase.
class OwnerScreen extends StatelessWidget {
  const OwnerScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.forOwners)),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => StaffView(state: state),
      ),
    );
  }
}
