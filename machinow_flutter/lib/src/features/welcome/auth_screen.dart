import 'package:material_ui/material_ui.dart';

import '../../services/account_service.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Sign up / log in. In the preview the buttons don't contact anyone: they
/// remember which one was tapped and carry on. In the live app they call
/// Firebase Auth: Google, email and password, and Apple in the iPhone and
/// Mac apps. LINE is preview-only for now.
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

  bool _busy = false;

  Future<void> _continue(String provider) async {
    final state = widget.state;
    if (state.isLive && provider == 'email') {
      final done = await showEmailSignIn(context, state, widget.role, createAccount: _signUp);
      if (done && mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      if (provider == 'Google') {
        await state.signInWithGoogle(widget.role);
      } else if (provider == 'Apple') {
        await state.signInWithApple(widget.role);
      } else {
        await state.signInPreview(provider, widget.role);
      }
      navigator.popUntil((route) => route.isFirst);
    } on SignInException catch (e) {
      final text = signInProblemText(l10n, e.problem);
      if (text != null) messenger.showSnackBar(SnackBar(content: Text(text)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;

    Widget provider(String name, IconData icon, String label, {Color? color, Color? text}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.sm),
          child: OutlinedButton.icon(
            onPressed: _busy ? null : () => _continue(name),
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
        padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.sm, Insets.xl, Insets.xxl),
        children: [
          const Align(alignment: Alignment.centerLeft, child: BrandMark(size: 52)),
          const SizedBox(height: Insets.lg),
          Text(
            _signUp ? l10n.signUpTitle : l10n.logInTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: Insets.xs),
          Text(
            widget.role == UserRole.owner ? l10n.ownerAccountWhy : l10n.customerAccountWhy,
            style: TextStyle(color: palette.inkMuted, height: 1.4),
          ),
          const SizedBox(height: Insets.xl),
          provider('Google', Icons.g_mobiledata_rounded, l10n.continueWithGoogle),
          if (widget.state.offersApple)
            provider(
              'Apple',
              Icons.apple_rounded,
              l10n.continueWithApple,
              color: palette.ink,
              text: palette.canvas,
            ),
          if (!widget.state.isLive) ...[
            provider(
              'LINE',
              Icons.chat_bubble_rounded,
              l10n.continueWithLine,
              color: const Color(0xFF06C755),
              text: Colors.white,
            ),
          ],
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
                Icon(Icons.info_outline_rounded, size: 18, color: palette.inkMuted),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    widget.state.isLive ? l10n.authLiveNote : l10n.authPreviewNote,
                    style: TextStyle(color: palette.inkMuted, fontSize: 13, height: 1.35),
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

/// The words for a sign-in problem, or null when there is nothing to say
/// (the person closed the window themselves).
String? signInProblemText(AppLocalizations l10n, SignInProblem problem) => switch (problem) {
  SignInProblem.cancelled => null,
  SignInProblem.differentAccount => l10n.signInDifferentAccount,
  SignInProblem.wrongPassword => l10n.signInWrongPassword,
  SignInProblem.emailInUse => l10n.signInEmailInUse,
  SignInProblem.weakPassword => l10n.signInWeakPassword,
  SignInProblem.badEmail => l10n.signInBadEmail,
  SignInProblem.network => l10n.signInNetwork,
  SignInProblem.other => l10n.signInOther,
};

/// Email and password form. True when the person is signed in.
Future<bool> showEmailSignIn(
  BuildContext context,
  AppState state,
  UserRole role, {
  required bool createAccount,
}) async {
  final done = await showDialog<bool>(
    context: context,
    builder: (_) => _EmailDialog(state: state, role: role, createAccount: createAccount),
  );
  return done ?? false;
}

class _EmailDialog extends StatefulWidget {
  const _EmailDialog({required this.state, required this.role, required this.createAccount});

  final AppState state;
  final UserRole role;
  final bool createAccount;

  @override
  State<_EmailDialog> createState() => _EmailDialogState();
}

class _EmailDialogState extends State<_EmailDialog> {
  static const minPasswordLength = 8;

  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final email = _email.text.trim();
    final password = _password.text;
    if (!email.contains('@') || email.length > 254) {
      setState(() => _error = l10n.signInBadEmail);
      return;
    }
    if (widget.createAccount && password.length < minPasswordLength) {
      setState(() => _error = l10n.signInWeakPassword);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.state.signInWithEmail(
        email,
        password,
        widget.role,
        createAccount: widget.createAccount,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on SignInException catch (e) {
      if (mounted) setState(() => _error = signInProblemText(l10n, e.problem));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.createAccount ? l10n.signUpTitle : l10n.logInTitle),
      content: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              maxLength: 254,
              decoration: InputDecoration(labelText: l10n.emailLabel, counterText: ''),
            ),
            const SizedBox(height: Insets.sm),
            TextField(
              controller: _password,
              obscureText: true,
              autofillHints: [
                widget.createAccount ? AutofillHints.newPassword : AutofillHints.password,
              ],
              maxLength: 128,
              decoration: InputDecoration(labelText: l10n.passwordLabel, counterText: ''),
              onSubmitted: (_) => _busy ? null : _submit(),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: Insets.sm),
                child: Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(widget.createAccount ? l10n.createAccountAction : l10n.logInAction),
        ),
      ],
    );
  }
}
