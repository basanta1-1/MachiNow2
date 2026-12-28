import 'package:flutter/foundation.dart';

/// The time customers and owners share. A phone's own clock can be wrong by
/// minutes or hours, which would make an old status look fresh or a fresh one
/// look old, so the difference to the server's clock is measured and added.
class ServerClock {
  ServerClock(this._askServer, {DateTime Function()? phone, Duration Function()? elapsed})
    : _phone = phone ?? DateTime.now,
      _elapsed = elapsed ?? _stopwatch();

  /// The server's time at the moment it answers, or null when it can't say.
  final Future<DateTime?> Function() _askServer;
  final DateTime Function() _phone;

  /// Time that passes evenly, whatever someone does to the phone's clock.
  final Duration Function() _elapsed;

  static Duration Function() _stopwatch() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  /// Answers are whole seconds and take a moment to arrive, so a smaller
  /// difference than this says nothing about the phone.
  static const _noise = Duration(seconds: 20);

  /// How long one answer is good for.
  static const _askAgainAfter = Duration(hours: 1);

  Duration _ahead = Duration.zero;
  ({DateTime phone, Duration elapsed})? _asked;

  DateTime now() => _phone().add(_ahead);

  /// Asks the server. Keeps the last known difference when it doesn't answer.
  Future<void> sync() async {
    final sent = _phone();
    try {
      final server = await _askServer();
      if (server == null) return;
      final received = _phone();
      final trip = received.difference(sent);
      // The phone's clock was set while waiting, or the answer took too long
      // to say anything exact.
      if (trip.isNegative || trip > const Duration(minutes: 1)) return;
      final ahead = server.difference(sent.add(trip ~/ 2));
      _ahead = ahead.abs() > _noise ? ahead : Duration.zero;
      _asked = (phone: received, elapsed: _elapsed());
    } on Exception catch (e) {
      debugPrint('Server time not known: $e');
    }
  }

  /// Asks again when there is no answer yet, when the last one is old, or when
  /// the phone's clock was set since. Cheap to call often.
  Future<void> syncIfNeeded() async {
    final asked = _asked;
    if (asked != null) {
      final byPhone = _phone().difference(asked.phone);
      final passed = _elapsed() - asked.elapsed;
      if ((byPhone - passed).abs() <= _noise && passed < _askAgainAfter) return;
    }
    await sync();
  }
}
