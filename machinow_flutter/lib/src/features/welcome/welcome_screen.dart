import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../domain/restaurant.dart';
import '../../theme/app_theme.dart';
import '../../widgets/noren.dart';
import 'auth_screen.dart';
import 'owner_intro_screen.dart';

/// First launch: "I'm hungry" or "I run a restaurant". Asked once; the
/// answer is remembered and can be changed in Settings.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  /// The role tapped first; the second step shows its sign-in choices.
  UserRole? _picked;

  AppState get state => widget.state;

  void _pick(UserRole? role) => setState(() => _picked = role);

  void _openAuth(UserRole role, {required bool signUp}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthScreen(state: state, role: role, startWithSignUp: signUp),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, 0),
                    child: ShopSign(
                      answer: Answer.free,
                      color: palette.brand,
                      strips: 88,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight * 0.4),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(28, 28, Insets.lg, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MachiNow',
                                style: TextStyle(
                                  color: palette.onBrand,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: Insets.lg),
                              Text(
                                l10n.welcomeHeadline,
                                style: TextStyle(
                                  color: palette.onBrand,
                                  fontSize: 28,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: Insets.sm),
                              Text(
                                l10n.welcomeSub,
                                style: TextStyle(
                                  color: palette.onBrand,
                                  fontSize: 16,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: Insets.xl),
                              const Align(child: DishPicture('momo', size: 208)),
                              const SizedBox(height: Insets.lg),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.lg),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: switch (_picked) {
                        null => _roleChoices(l10n),
                        UserRole.customer => _customerChoices(l10n),
                        UserRole.owner => _ownerChoices(l10n),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on _WelcomeScreenState {
  Widget _roleChoices(AppLocalizations l10n) => Column(
    key: const ValueKey('roles'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: Insets.xl),
      FilledButton(
        onPressed: () => _pick(UserRole.customer),
        style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
        child: Text(l10n.findPlace),
      ),
      const SizedBox(height: Insets.sm),
      TextButton(
        onPressed: () => _pick(UserRole.owner),
        style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
        child: Text(l10n.roleOwner),
      ),
    ],
  );

  Widget _customerChoices(AppLocalizations l10n) => _ChoicePanel(
    key: const ValueKey('customer'),
    note: l10n.customerAccountWhy,
    primaryLabel: l10n.exploreNoSignIn,
    primaryIcon: Icons.explore_rounded,
    onPrimary: () => state.setRole(UserRole.customer),
    secondaryLabel: l10n.logInOrSignUp,
    onSecondary: () => _openAuth(UserRole.customer, signUp: false),
    onBack: () => _pick(null),
  );

  Widget _ownerChoices(AppLocalizations l10n) => _ChoicePanel(
    key: const ValueKey('owner'),
    note: l10n.ownerAccountWhy,
    primaryLabel: l10n.ownerSignUp,
    primaryIcon: Icons.storefront_rounded,
    onPrimary: () =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => OwnerIntroScreen(state: state))),
    secondaryLabel: l10n.ownerLogIn,
    onSecondary: () => _openAuth(UserRole.owner, signUp: false),
    onBack: () => _pick(null),
  );
}

/// Step two of the welcome: the main action, a secondary one, and why.
class _ChoicePanel extends StatelessWidget {
  const _ChoicePanel({
    super.key,
    required this.note,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    required this.onBack,
  });

  final String note;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Insets.xxl),
        Material(
          color: palette.surface,
          borderRadius: const BorderRadius.all(Corners.lg),
          child: Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: onPrimary,
                  icon: Icon(primaryIcon),
                  label: Text(primaryLabel),
                ),
                const SizedBox(height: Insets.sm),
                OutlinedButton(onPressed: onSecondary, child: Text(secondaryLabel)),
                const SizedBox(height: Insets.md),
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.inkMuted, fontSize: 14, height: 1.4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Insets.sm),
        TextButton.icon(
          onPressed: onBack,
          style: TextButton.styleFrom(foregroundColor: palette.ink),
          icon: const Icon(Icons.arrow_back_rounded),
          label: Text(context.l10n.back),
        ),
      ],
    );
  }
}
