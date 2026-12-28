import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../domain/shop_checks.dart';
import '../../services/maps_links.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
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
          if (state.cannotConnect && state.restaurants.isEmpty) return const CannotConnect();
          final pending = state.pendingShops;
          final rejected = state.rejectedShops;
          if (pending.isEmpty && rejected.isEmpty) {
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
            padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.xxl),
            itemCount: 1 + pending.length + (rejected.isEmpty ? 0 : 1 + rejected.length),
            separatorBuilder: (_, _) => const SizedBox(height: Insets.lg),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Text(
                  pending.isEmpty
                      ? context.l10n.adminEmpty
                      : '${context.l10n.adminPendingCount(pending.length)} · '
                            '${context.l10n.adminChecklist}',
                  style: TextStyle(color: context.palette.inkMuted, height: 1.4),
                );
              }
              if (i <= pending.length) {
                return _PendingShop(state: state, restaurant: pending[i - 1]);
              }
              final at = i - pending.length - 2;
              return at < 0
                  ? SectionLabel(context.l10n.adminNotShown)
                  : _PendingShop(state: state, restaurant: rejected[at]);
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
    final l10n = context.l10n;
    final name = restaurant.name;
    await saveWithFeedback(
      context,
      () => approve ? state.approveShop(restaurant.id) : state.rejectShop(restaurant.id),
      done: approve ? l10n.adminApproved(name) : l10n.adminRejected(name),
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
            child: Text(text, style: TextStyle(color: palette.ink, height: 1.35)),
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
              pictureSize: 90,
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
                detail(
                  Icons.place_outlined,
                  [r.area, if (r.address.isNotEmpty) r.address].join(' · '),
                ),
                detail(
                  Icons.restaurant_menu_rounded,
                  [
                    for (final c in r.cuisines) cuisineName(context, c),
                    if (r.priceLevel > 0) priceDescription(l10n, r.priceLevel),
                    if (r.seats > 0) l10n.adminSeats(r.seats),
                  ].join(' · '),
                ),
                detail(Icons.call_outlined, hasPhone ? r.phone : '—'),
                detail(Icons.map_outlined, hasMapsLink ? r.mapsUrl : l10n.adminNoMapsLink),
                detail(
                  Icons.badge_outlined,
                  r.permitNumber.isEmpty ? l10n.adminNoPermit : r.permitNumber,
                ),
                if (r.specialDish.isNotEmpty) detail(Icons.star_outline_rounded, r.specialDish),
                if (r.openHours.isNotEmpty)
                  detail(Icons.schedule_rounded, formatOpenHours(r.openHours)),
                if (r.menu.isNotEmpty) detail(Icons.menu_book_rounded, r.menu),
                const SizedBox(height: Insets.md),
                _Flags(flags: state.reviewFlagsFor(r)),
                _CheckPhotos(state: state, restaurantId: r.id),
                const SizedBox(height: Insets.md),
                Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.sm,
                  children: [
                    if (hasPhone)
                      _LinkButton(
                        uri: Uri(scheme: 'tel', path: r.phone.replaceAll(' ', '')),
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
                    if (r.review == ReviewStatus.pending) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _decide(context, approve: false),
                          style: OutlinedButton.styleFrom(foregroundColor: context.palette.danger),
                          icon: const Icon(Icons.close_rounded),
                          label: Text(l10n.adminReject),
                        ),
                      ),
                      const SizedBox(width: Insets.md),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _decide(context, approve: true),
                        style: FilledButton.styleFrom(
                          backgroundColor: context.palette.positive,
                          foregroundColor: context.palette.canvas,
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
  const _LinkButton({required this.uri, required this.icon, required this.label});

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

/// Red flags (or an all-clear) for the shop under review.
class _Flags extends StatelessWidget {
  const _Flags({required this.flags});

  final List<ReviewFlag> flags;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (flags.isEmpty) {
      return Tag(
        l10n.flagNone,
        icon: Icons.check_circle_rounded,
        color: context.palette.positive,
        background: const Color(0x221E7A4F),
      );
    }
    String text(ReviewFlag flag) => switch (flag) {
      ReviewFlag.noMapsLink => l10n.flagNoMapsLink,
      ReviewFlag.pinFarFromMaps => l10n.flagPinFar,
      ReviewFlag.shortLinkUnchecked => l10n.flagShortLink,
      ReviewFlag.phoneUsedByAnotherShop => l10n.flagPhoneReused,
      ReviewFlag.mobilePhone => l10n.flagMobilePhone,
      ReviewFlag.noPermit => l10n.flagNoPermit,
      ReviewFlag.noStorefrontPhoto => l10n.flagNoStorefront,
      ReviewFlag.sameNameNearby => l10n.flagSameName,
    };
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final flag in flags)
          Tag(
            text(flag),
            icon: Icons.flag_rounded,
            color: context.palette.danger,
            background: const Color(0x1FB42318),
          ),
      ],
    );
  }
}

/// The permit and storefront photos the owner sent, if any.
class _CheckPhotos extends StatelessWidget {
  const _CheckPhotos({required this.state, required this.restaurantId});

  final AppState state;
  final String restaurantId;

  @override
  Widget build(BuildContext context) {
    final photos = [
      (context.l10n.permitPhoto, state.checkPhoto(restaurantId, CheckPhoto.permit)),
      (context.l10n.storefrontPhoto, state.checkPhoto(restaurantId, CheckPhoto.storefront)),
    ].where((p) => p.$2 != null).toList();
    if (photos.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Insets.md),
      child: Row(
        children: [
          for (final (label, bytes) in photos) ...[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(Corners.sm),
                        image: DecorationImage(
                          image: ResizeImage(MemoryImage(bytes!), width: 600),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(label, style: TextStyle(color: context.palette.inkMuted, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: Insets.sm),
          ],
        ],
      ),
    );
  }
}
