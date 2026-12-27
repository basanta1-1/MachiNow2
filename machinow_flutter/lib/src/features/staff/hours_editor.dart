import 'package:material_ui/material_ui.dart';

import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Opening hours while they are being edited, possibly half filled in.
@immutable
class ShopHours {
  const ShopHours({
    this.opens,
    this.closes,
    this.hasBreak = false,
    this.breakStarts,
    this.breakEnds,
    this.closedDays = const {},
  });

  factory ShopHours.of(Restaurant? r) {
    final hours = r?.openHours ?? const <int>[];
    final hasBreak = hours.length == 4;
    return ShopHours(
      opens: hours.firstOrNull,
      closes: hours.lastOrNull,
      hasBreak: hasBreak,
      breakStarts: hasBreak ? hours[1] : null,
      breakEnds: hasBreak ? hours[2] : null,
      closedDays: {...?r?.closedDays},
    );
  }

  final int? opens;
  final int? closes;
  final bool hasBreak;
  final int? breakStarts;
  final int? breakEnds;
  final Set<int> closedDays;

  /// As stored in [Restaurant.openHours]: empty when nothing is filled in,
  /// null when it doesn't add up yet.
  List<int>? get minutes {
    final times = [
      opens,
      if (hasBreak) ...[breakStarts, breakEnds],
      closes,
    ];
    if (opens == null && closes == null) return const [];
    if (times.contains(null)) return null;
    final hours = times.nonNulls.toList();
    return isValidOpenHours(hours) ? hours : null;
  }
}

class HoursEditor extends StatelessWidget {
  const HoursEditor({super.key, required this.value, required this.onChanged});

  final ShopHours value;
  final ValueChanged<ShopHours> onChanged;

  static const _step = 30;
  static const _earliest = 5 * 60;

  void _change({
    int? Function()? opens,
    int? Function()? closes,
    bool? hasBreak,
    int? Function()? breakStarts,
    int? Function()? breakEnds,
    Set<int>? closedDays,
  }) => onChanged(
    ShopHours(
      opens: opens == null ? value.opens : opens(),
      closes: closes == null ? value.closes : closes(),
      hasBreak: hasBreak ?? value.hasBreak,
      breakStarts: breakStarts == null ? value.breakStarts : breakStarts(),
      breakEnds: breakEnds == null ? value.breakEnds : breakEnds(),
      closedDays: closedDays ?? value.closedDays,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    Widget time(String label, int? minutes, ValueChanged<int?> onPicked) => Expanded(
      child: DropdownButtonFormField<int?>(
        key: ValueKey((label, minutes)),
        initialValue: minutes,
        isExpanded: true,
        menuMaxHeight: 320,
        decoration: InputDecoration(labelText: label),
        items: [
          DropdownMenuItem(child: Text(l10n.notSetTime)),
          for (var m = _earliest; m <= Restaurant.latestClosing; m += _step)
            DropdownMenuItem(value: m, child: Text(formatClock(m))),
          // A time saved some other way, e.g. 11:15.
          if (minutes != null && (minutes < _earliest || minutes % _step != 0))
            DropdownMenuItem(value: minutes, child: Text(formatClock(minutes))),
        ],
        onChanged: onPicked,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.infoHours),
        Row(
          children: [
            time(l10n.setupOpens, value.opens, (m) => _change(opens: () => m)),
            const SizedBox(width: Insets.sm),
            time(l10n.setupCloses, value.closes, (m) => _change(closes: () => m)),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.setupBreak),
          value: value.hasBreak,
          onChanged: (on) => _change(hasBreak: on),
        ),
        if (value.hasBreak)
          Row(
            children: [
              time(l10n.setupBreakStarts, value.breakStarts, (m) => _change(breakStarts: () => m)),
              const SizedBox(width: Insets.sm),
              time(l10n.setupBreakEnds, value.breakEnds, (m) => _change(breakEnds: () => m)),
            ],
          ),
        if (value.minutes == null)
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm),
            child: Text(
              l10n.setupHoursInvalid,
              style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13),
            ),
          ),
        const SizedBox(height: Insets.md),
        SectionLabel(l10n.setupClosedOn),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var day = DateTime.monday; day <= DateTime.sunday; day++)
              FilterChip(
                label: Text(weekdayName(context, day)),
                selected: value.closedDays.contains(day),
                showCheckmark: false,
                onSelected: (on) => _change(
                  closedDays: on ? {...value.closedDays, day} : value.closedDays.difference({day}),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
