import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../domain/shop_time.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// "Before you go": address, hours, phone, price and a short menu. What the
/// restaurant hasn't added is said plainly instead of left out.
class RestaurantInfo extends StatelessWidget {
  const RestaurantInfo({super.key, required this.restaurant, required this.now});

  final Restaurant restaurant;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    final palette = context.palette;
    final menu = r.menuLines;
    final showsPhone = r.showPhone && isValidPhone(r.phone);
    final missing = [
      if (r.address.isEmpty) l10n.infoAddress,
      if (r.openHours.isEmpty) l10n.infoHours,
      if (!showsPhone) l10n.infoPhone,
      if (menu.isEmpty) l10n.infoMenu,
    ];
    final closedToday = r.closedDays.contains(shopTime(now).weekday);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(l10n.infoTitle),
          if (r.address.isNotEmpty)
            _Row(
              icon: Icons.place_outlined,
              label: l10n.infoAddress,
              child: SelectableText(r.address, style: _valueStyle),
            ),
          if (r.openHours.isNotEmpty)
            _Row(
              icon: Icons.schedule_rounded,
              label: l10n.infoHours,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatOpenHours(r.openHours), style: _valueStyle),
                  if (r.closedDays.isNotEmpty)
                    Text(
                      [
                        l10n.infoClosedOn(
                          [for (final d in r.closedDays) weekdayName(context, d)].join(', '),
                        ),
                        if (closedToday) l10n.infoClosedToday,
                      ].join(' · '),
                      style: TextStyle(color: palette.inkMuted),
                    ),
                ],
              ),
            ),
          if (showsPhone)
            _Row(
              icon: Icons.call_outlined,
              label: l10n.infoPhone,
              child: Link(
                uri: Uri(scheme: 'tel', path: r.phone.replaceAll(' ', '')),
                builder: (context, call) => InkWell(
                  onTap: call,
                  child: Text(
                    r.phone,
                    style: _valueStyle.copyWith(
                      color: palette.brandDark,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
          if (r.priceLevel > 0)
            _Row(
              icon: Icons.payments_outlined,
              label: l10n.infoPrice,
              child: Text(priceDescription(l10n, r.priceLevel), style: _valueStyle),
            ),
          if (menu.isNotEmpty)
            _Row(
              icon: Icons.restaurant_menu_rounded,
              label: l10n.infoMenu,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in menu) _MenuLine(line),
                  const SizedBox(height: Insets.xs),
                  Text(
                    l10n.infoMenuNote,
                    style: TextStyle(color: palette.inkMuted, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          if (missing.isNotEmpty)
            Text(
              l10n.infoMissing(missing.join(context.isJapanese ? '、' : ', ')),
              style: TextStyle(color: palette.inkMuted, fontSize: 13, height: 1.4),
            ),
        ],
      ),
    );
  }

  static const _valueStyle = TextStyle(fontWeight: FontWeight.w600, fontSize: 15, height: 1.4);
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.child});

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: palette.inkMuted),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: palette.inkMuted, fontSize: 13)),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Chicken momo ¥800" with the price lined up on the right.
class _MenuLine extends StatelessWidget {
  const _MenuLine(this.line);

  final String line;

  static final _price = RegExp(r'^(.*\S)\s+([¥￥]?\s?[0-9][0-9,]*\s?円?)$');

  @override
  Widget build(BuildContext context) {
    final match = _price.firstMatch(line);
    const style = TextStyle(fontSize: 15, height: 1.5);
    if (match == null) return Text(line, style: style);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(match[1]!, style: style)),
        const SizedBox(width: Insets.md),
        Text(match[2]!, style: style.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
