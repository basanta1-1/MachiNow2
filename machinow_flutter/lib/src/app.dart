import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'features/home/home_shell.dart';
import 'state/app_state.dart';
import 'text/texts.dart';
import 'theme/app_theme.dart';

class MachiNowApp extends StatelessWidget {
  const MachiNowApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: state, builder: (context, _) => _app());
  }

  Widget _app() {
    final code = state.languageCode;
    return MaterialApp(
      title: 'MachiNow',
      // English or Japanese: the user's pick, else the phone's language.
      locale: code == null ? null : Locale(code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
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
