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
    // Only language and theme rebuild the whole app. Live updates rebuild
    // the screens that listen to [state] themselves.
    return ValueListenableBuilder<Appearance>(
      valueListenable: state.appearance,
      builder: (context, look, _) => _app(look),
    );
  }

  Widget _app(Appearance look) {
    final code = look.languageCode;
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
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: switch (look.theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      // On tablets and desktop browsers keep a phone-width column, centred.
      builder: (context, child) => ColoredBox(
        color: context.palette.canvas,
        child: Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: child),
        ),
      ),
      home: HomeShell(state: state),
    );
  }
}
