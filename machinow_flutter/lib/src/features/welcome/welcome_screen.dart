import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// First launch: "I'm hungry" or "I run a restaurant". Asked once; the
/// answer is remembered and can be changed in Settings.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.sunset),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(Insets.xl),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - Insets.xl * 2),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: Insets.xxl),
                        _RoleCard(
                          emoji: '🍛',
                          title: l10n.roleHungry,
                          body: l10n.roleHungryBody,
                          onTap: () => state.setRole(UserRole.customer),
                        ),
                        const SizedBox(height: Insets.md),
                        _RoleCard(
                          emoji: '🍽',
                          title: l10n.roleOwner,
                          body: l10n.roleOwnerBody,
                          onTap: () => state.setRole(UserRole.owner),
                        ),
                        const SizedBox(height: Insets.lg),
                        Text(
                          l10n.roleSwitchLater,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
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
                child: Text(emoji, style: const TextStyle(fontSize: 30, height: 1)),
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
