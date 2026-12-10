import 'package:material_ui/material_ui.dart';

import 'features/home/home_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class MachiNowApp extends StatelessWidget {
  const MachiNowApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MachiNow',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // On tablets and desktop browsers keep a phone-width column, centred.
      builder: (context, child) => ColoredBox(
        color: AppColors.canvas,
        child: Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: child),
        ),
      ),
      home: HomeShell(state: state),
    );
  }
}
