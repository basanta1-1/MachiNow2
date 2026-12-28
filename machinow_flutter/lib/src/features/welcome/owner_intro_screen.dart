import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'auth_screen.dart';

/// What an owner gets, what it costs and how joining works, before anyone is
/// asked to create an account.
class OwnerIntroScreen extends StatelessWidget {
  const OwnerIntroScreen({super.key, required this.state});

  final AppState state;

  void _openAuth(BuildContext context, {required bool signUp}) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => AuthScreen(state: state, role: UserRole.owner, startWithSignUp: signUp),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final steps = [
      l10n.ownerIntroStep1,
      l10n.ownerIntroStep2,
      l10n.ownerIntroStep3,
      l10n.ownerIntroStep4,
    ];

    Widget line(Widget leading, String text) => Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leading,
          const SizedBox(width: Insets.md),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.4))),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.sm, Insets.xl, Insets.xxl),
        children: [
          Text(l10n.welcomeTitle, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: Insets.sm),
          Text(l10n.welcomeBody, style: TextStyle(color: palette.inkMuted, height: 1.4)),
          const SizedBox(height: Insets.xl),
          for (final (icon, text) in [
            (Icons.touch_app_outlined, l10n.welcomePoint1),
            (Icons.lock_outline_rounded, l10n.welcomePoint2),
            (Icons.schedule_rounded, l10n.welcomePoint3),
            (Icons.sell_outlined, l10n.ownerIntroFree),
          ])
            line(Icon(icon, color: context.palette.brand, size: 22), text),
          const SizedBox(height: Insets.md),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(l10n.ownerIntroHow),
                const SizedBox(height: Insets.xs),
                for (final (i, step) in steps.indexed)
                  line(
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: palette.brandSoft,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: palette.brandDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    step,
                  ),
              ],
            ),
          ),
          const SizedBox(height: Insets.xl),
          FilledButton.icon(
            onPressed: () => _openAuth(context, signUp: true),
            icon: const Icon(Icons.storefront_rounded),
            label: Text(l10n.ownerSignUp),
          ),
          const SizedBox(height: Insets.sm),
          OutlinedButton(
            onPressed: () => _openAuth(context, signUp: false),
            child: Text(l10n.ownerLogIn),
          ),
        ],
      ),
    );
  }
}
