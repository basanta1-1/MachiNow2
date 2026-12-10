import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Sign up / log in. In the preview the buttons don't contact anyone: they
/// remember which one was tapped and carry on. At launch each button calls
/// Firebase Auth (Google, Apple, LINE via OpenID Connect, email link), so
/// the app never handles a password.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.state,
    required this.role,
    required this.startWithSignUp,
  });

  final AppState state;
  final UserRole role;
  final bool startWithSignUp;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _signUp = widget.startWithSignUp;

  Future<void> _continue(String provider) async {
    final navigator = Navigator.of(context);
    await widget.state.signInPreview(provider, widget.role);
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;

    Widget provider(
      String name,
      IconData icon,
      String label, {
      Color? color,
      Color? text,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: OutlinedButton.icon(
        onPressed: () => _continue(name),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          backgroundColor: color,
          foregroundColor: text,
          side: color == null ? null : BorderSide(color: color),
        ),
        icon: Icon(icon),
        label: Text(label),
      ),
    );

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          Insets.xl,
          Insets.sm,
          Insets.xl,
          Insets.xxl,
        ),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: BrandMark(size: 52),
          ),
          const SizedBox(height: Insets.lg),
          Text(
            _signUp ? l10n.signUpTitle : l10n.logInTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: Insets.xs),
          Text(
            widget.role == UserRole.owner
                ? l10n.ownerAccountWhy
                : l10n.customerAccountWhy,
            style: TextStyle(color: palette.inkMuted, height: 1.4),
          ),
          const SizedBox(height: Insets.xl),
          provider(
            'Google',
            Icons.g_mobiledata_rounded,
            l10n.continueWithGoogle,
          ),
          provider(
            'Apple',
            Icons.apple_rounded,
            l10n.continueWithApple,
            color: palette.ink,
            text: palette.canvas,
          ),
          provider(
            'LINE',
            Icons.chat_bubble_rounded,
            l10n.continueWithLine,
            color: const Color(0xFF06C755),
            text: Colors.white,
          ),
          provider('email', Icons.mail_outline_rounded, l10n.continueWithEmail),
          const SizedBox(height: Insets.sm),
          TextButton(
            onPressed: () => setState(() => _signUp = !_signUp),
            child: Text(_signUp ? l10n.haveAccountLogIn : l10n.newHereSignUp),
          ),
          const SizedBox(height: Insets.lg),
          Container(
            padding: const EdgeInsets.all(Insets.md),
            decoration: BoxDecoration(
              color: palette.fill,
              borderRadius: const BorderRadius.all(Corners.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: palette.inkMuted,
                ),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    l10n.authPreviewNote,
                    style: TextStyle(
                      color: palette.inkMuted,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
