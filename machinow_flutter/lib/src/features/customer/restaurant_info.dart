import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../domain/shop_time.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';

/// Address, hours and phone. What the restaurant hasn't added is said plainly
/// instead of left out.
class VisitInfo extends StatelessWidget {
  const VisitInfo({super.key, required this.restaurant, required this.now});

  final Restaurant restaurant;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    final palette = context.palette;
    final showsPhone = r.showPhone && isValidPhone(r.phone);
    final missing = [
      if (r.address.isEmpty) l10n.infoAddress,
      if (r.openHours.isEmpty) l10n.infoHours,
      if (!showsPhone) l10n.infoPhone,
      if (r.menuLines.isEmpty) l10n.infoMenu,
    ];
    final closedToday = r.closedDays.contains(shopTime(now).weekday);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              uri: phoneLink(r),
              builder: (context, call) => InkWell(
                onTap: call,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                  alignment: AlignmentDirectional.centerStart,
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
          ),
        if (missing.isNotEmpty)
          Text(
            l10n.infoMissing(missing.join(context.isJapanese ? '、' : ', ')),
            style: TextStyle(color: palette.inkMuted, fontSize: 14, height: 1.4),
          ),
      ],
    );
  }

  static const _valueStyle = TextStyle(fontWeight: FontWeight.w600, fontSize: 15, height: 1.4);
}

Uri phoneLink(Restaurant r) => Uri(scheme: 'tel', path: r.phone.replaceAll(' ', ''));

/// A part of the restaurant page: a line, a heading, and what belongs to it.
class InfoSection extends StatelessWidget {
  const InfoSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: Insets.xl),
    padding: const EdgeInsets.only(top: Insets.lg),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.palette.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        const SizedBox(height: Insets.md),
        child,
      ],
    ),
  );
}

/// The short menu the restaurant typed, prices lined up on the right.
class ShopMenu extends StatelessWidget {
  const ShopMenu({super.key, required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final line in lines) _MenuLine(line),
      const SizedBox(height: Insets.xs),
      Text(
        context.l10n.infoMenuNote,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.palette.inkMuted),
      ),
    ],
  );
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
                Text(label, style: TextStyle(color: palette.inkMuted, fontSize: 14)),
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
    const style = TextStyle(fontSize: 16, height: 1.8);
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
