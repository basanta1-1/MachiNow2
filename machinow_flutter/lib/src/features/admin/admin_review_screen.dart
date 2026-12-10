import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/cuisines.dart';
import '../../domain/restaurant.dart';
import '../../services/maps_links.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// The MachiNow team's queue of new shops. Each one is checked once (call
/// the shop, compare with its Google Maps listing), then approved or
/// rejected. Only approved shops are shown to customers.
class AdminReviewScreen extends StatelessWidget {
  const AdminReviewScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.adminReview)),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final pending = state.pendingShops;
          if (pending.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(Insets.xl),
                child: Text(
                  context.l10n.adminEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.palette.inkMuted),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              Insets.lg,
              Insets.sm,
              Insets.lg,
              Insets.xxl,
            ),
            itemCount: pending.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: Insets.lg),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Text(
                  '${context.l10n.adminPendingCount(pending.length)} · ${context.l10n.adminChecklist}',
                  style: TextStyle(
                    color: context.palette.inkMuted,
                    height: 1.4,
                  ),
                );
              }
              return _PendingShop(state: state, restaurant: pending[i - 1]);
            },
          );
        },
      ),
    );
  }
}

class _PendingShop extends StatelessWidget {
  const _PendingShop({required this.state, required this.restaurant});

  final AppState state;
  final Restaurant restaurant;

  Future<void> _decide(BuildContext context, {required bool approve}) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final name = restaurant.name;
    await (approve
        ? state.approveShop(restaurant.id)
        : state.rejectShop(restaurant.id));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            approve ? l10n.adminApproved(name) : l10n.adminRejected(name),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    final palette = context.palette;
    final hasMapsLink = isGoogleMapsLink(r.mapsUrl);
    final hasPhone = isValidPhone(r.phone);

    Widget detail(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: Insets.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: palette.inkMuted),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: palette.ink, height: 1.35),
            ),
          ),
        ],
      ),
    );

    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 110,
            child: RestaurantCover(
              cuisines: r.cuisines,
              photo: state.photoOf(r.id),
              emojiSize: 44,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.name, style: Theme.of(context).textTheme.titleLarge),
                if (r.createdAt ?? r.updatedAt case final at?)
                  Text(
                    l10n.adminSubmitted(formatAgo(l10n, at, state.now)),
                    style: TextStyle(color: palette.inkFaint, fontSize: 13),
                  ),
                const SizedBox(height: Insets.sm),
                detail(Icons.place_outlined, r.area),
                detail(
                  Icons.restaurant_menu_rounded,
                  [
                    for (final c in r.cuisines) cuisineName(context, c),
                    if (r.priceLevel > 0) priceLabel(r.priceLevel),
                    if (r.seats > 0) l10n.adminSeats(r.seats),
                  ].join(' · '),
                ),
                detail(Icons.call_outlined, hasPhone ? r.phone : '—'),
                detail(
                  Icons.map_outlined,
                  hasMapsLink ? r.mapsUrl : l10n.adminNoMapsLink,
                ),
                const SizedBox(height: Insets.md),
                Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.sm,
                  children: [
                    if (hasPhone)
                      _LinkButton(
                        uri: Uri(
                          scheme: 'tel',
                          path: r.phone.replaceAll(' ', ''),
                        ),
                        icon: Icons.call_rounded,
                        label: l10n.adminCall,
                      ),
                    if (hasMapsLink)
                      _LinkButton(
                        uri: Uri.parse(r.mapsUrl),
                        icon: Icons.open_in_new_rounded,
                        label: l10n.adminOpenMaps,
                      ),
                    _LinkButton(
                      uri: MapsLinks.googleDirections(r.latitude, r.longitude),
                      icon: Icons.push_pin_outlined,
                      label: l10n.adminPinMap,
                    ),
                  ],
                ),
                const SizedBox(height: Insets.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _decide(context, approve: false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFB42318),
                        ),
                        icon: const Icon(Icons.close_rounded),
                        label: Text(l10n.adminReject),
                      ),
                    ),
                    const SizedBox(width: Insets.md),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _decide(context, approve: true),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1E7A4F),
                          minimumSize: const Size(0, 48),
                        ),
                        icon: const Icon(Icons.check_rounded),
                        label: Text(l10n.adminApprove),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A real link (an <a> on the web), so tel: and map links work everywhere.
class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.uri,
    required this.icon,
    required this.label,
  });

  final Uri uri;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Link(
      uri: uri,
      target: LinkTarget.blank,
      builder: (context, followLink) => OutlinedButton.icon(
        onPressed: followLink,
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
        icon: Icon(icon, size: 18),
        label: Text(label),
      ),
    );
  }
}
