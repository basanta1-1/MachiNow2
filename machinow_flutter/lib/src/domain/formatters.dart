/// Language-neutral number formats. Pure Dart, so they are unit tested.
/// Sentences live in `text/texts.dart`.
library;

/// Assumes 80 m a minute on foot, and streets about 1.3x longer than a
/// straight line.
const _walkMetersPerMinute = 80.0;
const _streetDetourFactor = 1.3;

int walkMinutes(double meters) =>
    (meters * _streetDetourFactor / _walkMetersPerMinute).round().clamp(1, 1 << 20);

/// Longer than this and nobody would walk, so no walking time is shown.
const maxWalkMinutes = 45;

/// Minutes on foot, or null when it is too far to walk.
int? sensibleWalkMinutes(double meters) {
  final minutes = walkMinutes(meters);
  return minutes > maxWalkMinutes ? null : minutes;
}

/// [660, 900, 1020, 1500] -> "11:00–15:00, 17:00–1:00"
String formatOpenHours(List<int> minutes) => [
  for (var i = 0; i + 1 < minutes.length; i += 2)
    '${formatClock(minutes[i])}–${formatClock(minutes[i + 1])}',
].join(', ');

/// Minutes after midnight as "11:00". Past 24:00 wraps to the next morning.
String formatClock(int minutes) =>
    '${minutes ~/ 60 % 24}:${(minutes % 60).toString().padLeft(2, '0')}';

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
