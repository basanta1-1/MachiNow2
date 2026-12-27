import 'package:material_ui/material_ui.dart';

import '../../domain/cuisines.dart';
import '../../domain/place_filters.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/noren.dart';

/// "What do you feel like?" as pictures: the dish filters, side by side.
class DishPicker extends StatelessWidget {
  const DishPicker({super.key, required this.picked, required this.available, required this.onTap});

  final Set<PlaceFilter> picked;

  /// Dishes some shop serves; the others are greyed out. Null while loading.
  final Set<PlaceFilter>? available;
  final ValueChanged<PlaceFilter> onTap;

  static final dishes = [
    for (final f in PlaceFilter.values)
      if (f.kind == FilterKind.dish) f,
  ];

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    // Side by side on a phone, not spread across a tablet.
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final f in dishes) Expanded(child: _dish(context, f))],
        ),
      ),
    ),
  );

  Widget _dish(BuildContext context, PlaceFilter filter) {
    final palette = context.palette;
    final on = picked.contains(filter);
    final enabled = on || (available?.contains(filter) ?? true);
    return Semantics(
      button: true,
      selected: on,
      enabled: enabled,
      child: InkWell(
        borderRadius: const BorderRadius.all(Corners.lg),
        onTap: enabled ? () => onTap(filter) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Insets.xs),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: on ? palette.brand : Colors.transparent, width: 3),
                ),
                child: DishPicture(dishPicture([filter.tag!]), size: 64, faded: !enabled),
              ),
              const SizedBox(height: 2),
              Text(
                filterLabel(context, filter),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  color: enabled ? palette.ink : palette.inkMuted.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
