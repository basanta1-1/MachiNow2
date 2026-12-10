/// Language-neutral number formats. Pure Dart, so they are unit tested.
/// Sentences live in `text/texts.dart`.
library;

/// GUESS: people walk about 80 m a minute, and streets are ~1.3x longer than
/// a straight line.
const _walkMetersPerMinute = 80.0;
const _streetDetourFactor = 1.3;

int walkMinutes(double meters) =>
    (meters * _streetDetourFactor / _walkMetersPerMinute).round().clamp(
      1,
      1 << 20,
    );

String formatDistance(double meters) {
  final roundedMeters = (meters / 10).round() * 10;
  if (roundedMeters < 1000) return '$roundedMeters m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

/// [12, 13, 18, 19, 20] -> "12:00–14:00, 18:00–21:00"
String formatHours(List<int> hours) {
  if (hours.isEmpty) return '';
  final sorted = {...hours}.toList()..sort();
  final ranges = <String>[];
  var start = sorted.first;
  var previous = start;
  for (final hour in sorted.skip(1)) {
    if (hour == previous + 1) {
      previous = hour;
      continue;
    }
    ranges.add('$start:00–${previous + 1}:00');
    start = previous = hour;
  }
  ranges.add('$start:00–${previous + 1}:00');
  return ranges.join(', ');
}
