import 'package:material_ui/material_ui.dart';

import '../../data/insights_store.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// "Your shop": how many people looked, asked for directions, shared and
/// saved. Today or the last 7 days.
class InsightsPanel extends StatefulWidget {
  const InsightsPanel({super.key, required this.state});

  final AppState state;

  @override
  State<InsightsPanel> createState() => _InsightsPanelState();
}

class _InsightsPanelState extends State<InsightsPanel> {
  int _days = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counts = widget.state.myInsights(days: _days);
    final tiles = [
      (Icons.visibility_outlined, l10n.insightViews, counts[InsightKind.view]!),
      (Icons.directions_walk_rounded, l10n.insightDirections, counts[InsightKind.directions]!),
      (Icons.send_rounded, l10n.insightShares, counts[InsightKind.share]!),
      (Icons.favorite_border_rounded, l10n.insightSaves, counts[InsightKind.save]!),
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights_rounded, color: context.palette.brand),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  l10n.insightsTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
              ),
              SegmentedButton<int>(
                showSelectedIcon: false,
                style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(48, 48))),
                segments: [
                  ButtonSegment(value: 1, label: Text(l10n.insightsToday)),
                  ButtonSegment(value: 7, label: Text(l10n.insightsWeek)),
                ],
                selected: {_days},
                onSelectionChanged: (value) => setState(() => _days = value.first),
              ),
            ],
          ),
          const SizedBox(height: Insets.md),
          Row(
            children: [
              for (final (icon, label, count) in tiles)
                Expanded(
                  child: Column(
                    children: [
                      Icon(icon, size: 20, color: context.palette.inkMuted),
                      const SizedBox(height: 2),
                      Text(
                        '$count',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.palette.inkMuted, fontSize: 14),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: Insets.sm),
          Text(
            widget.state.isLive ? l10n.insightsLiveNote : l10n.insightsPreviewNote,
            style: TextStyle(color: context.palette.inkFaint, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
