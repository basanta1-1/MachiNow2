import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../data/insights_store.dart';
import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';

/// Opens the route in the phone's map app. A real link (an <a> tag on the
/// web), so it works even where pop-ups are blocked.
class DirectionsButton extends StatelessWidget {
  const DirectionsButton({
    super.key,
    required this.state,
    required this.restaurant,
    this.filled = true,
    this.style,
  });

  final AppState state;
  final Restaurant restaurant;
  final bool filled;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) => Link(
    uri: state.directionsTo(restaurant),
    target: LinkTarget.blank,
    builder: (context, followLink) {
      void open() {
        state.recordInsight(restaurant.id, InsightKind.directions);
        followLink?.call();
      }

      const icon = Icon(Icons.directions_rounded);
      final label = Text(context.l10n.directions);
      return filled
          ? FilledButton.icon(onPressed: open, style: style, icon: icon, label: label)
          : OutlinedButton.icon(onPressed: open, style: style, icon: icon, label: label);
    },
  );
}
