/// [now] as the clock on the wall of the shop shows it. Every shop is in
/// Japan, which has no summer time, so a visitor's phone set to another time
/// zone still gets the right opening hours.
///
/// Only read the hour, minute and weekday from it; it is not a moment to
/// compare with other times.
DateTime shopTime(DateTime now) => now.toUtc().add(const Duration(hours: 9));
