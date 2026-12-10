import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'auth_screen.dart';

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
        builder: (_) =>
            AuthScreen(state: state, role: role, startWithSignUp: signUp),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.sunset),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RepaintBoundary(child: _WelcomeArt()),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.all(Insets.xl),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - Insets.xl * 2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: Insets.xl),
                            const Row(
                              children: [
                                BrandMark(size: 48),
                                SizedBox(width: Insets.md),
                                Text(
                                  'MachiNow',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: Insets.xxl),
                            Text(
                              l10n.welcomeHeadline,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                height: 1.1,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1,
                              ),
                            ),
                          ],
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: switch (_picked) {
                            null => _roleChoices(l10n),
                            UserRole.customer => _customerChoices(l10n),
                            UserRole.owner => _ownerChoices(l10n),
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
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
      const SizedBox(height: Insets.xxl),
      _RoleCard(
        emoji: '🍛',
        title: l10n.roleHungry,
        body: l10n.roleHungryBody,
        onTap: () => _pick(UserRole.customer),
      ),
      const SizedBox(height: Insets.md),
      _RoleCard(
        emoji: '🍽',
        title: l10n.roleOwner,
        body: l10n.roleOwnerBody,
        onTap: () => _pick(UserRole.owner),
      ),
      const SizedBox(height: Insets.lg),
      Text(
        l10n.roleSwitchLater,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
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
    onPrimary: () => _openAuth(UserRole.owner, signUp: true),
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
                OutlinedButton(
                  onPressed: onSecondary,
                  child: Text(secondaryLabel),
                ),
                const SizedBox(height: Insets.md),
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.inkMuted,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Insets.sm),
        TextButton.icon(
          onPressed: onBack,
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          icon: const Icon(Icons.arrow_back_rounded),
          label: Text(context.l10n.back),
        ),
      ],
    );
  }
}

/// Background art: floating food bubbles and a couple of "live" chips, drawn
/// once (static, behind a RepaintBoundary) so it costs nothing after start.
class _WelcomeArt extends StatelessWidget {
  const _WelcomeArt();

  static const _bubbles = [
    // emoji, x (0-1), y (0-1), size, turn. Kept between the headline and
    // the role cards so nothing covers text.
    ('🍛', 0.80, 0.36, 88.0, 0.05),
    ('🥟', 0.14, 0.40, 74.0, -0.06),
    ('🍚', 0.50, 0.47, 60.0, 0.08),
    ('🫓', 0.92, 0.53, 52.0, -0.04),
    ('🍗', 0.30, 0.56, 48.0, 0.1),
    ('🥗', 0.06, 0.58, 44.0, 0.0),
    ('🍲', 0.68, 0.60, 42.0, -0.08),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, size) {
        final w = size.maxWidth;
        final h = size.maxHeight;
        return Stack(
          children: [
            // Soft glow at the top right and a darker base so cards pop.
            Positioned(
              right: -w * 0.3,
              top: -w * 0.3,
              child: Container(
                width: w * 0.9,
                height: w * 0.9,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x55FFE29A), Color(0x00FFE29A)],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.22),
                    ],
                    stops: const [0.5, 1],
                  ),
                ),
              ),
            ),
            for (final (emoji, x, y, d, turn) in _bubbles)
              Positioned(
                left: x * w - d / 2,
                top: y * h,
                child: Transform.rotate(
                  angle: turn * 6.283,
                  child: Container(
                    width: d,
                    height: d,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(d * 0.32),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      emoji,
                      style: TextStyle(fontSize: d * 0.5, height: 1),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: w * 0.40,
              top: h * 0.375,
              child: _LiveChip(context.l10n.statusSeatsFree, 0xFF1E7A4F),
            ),
            Positioned(
              left: w * 0.50,
              top: h * 0.575,
              child: _LiveChip(context.l10n.waitMinutes(10), 0xFFB4530F),
            ),
          ],
        );
      },
    );
  }
}

class _LiveChip extends StatelessWidget {
  const _LiveChip(this.text, this.color);

  final String text;
  final int color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Corners.pill),
        boxShadow: [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Color(color),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: Color(color),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.emoji,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      borderRadius: const BorderRadius.all(Corners.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.brandSoft,
                  borderRadius: const BorderRadius.all(Corners.md),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 30, height: 1),
                ),
              ),
              const SizedBox(width: Insets.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(body, style: TextStyle(color: palette.inkMuted)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: palette.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
