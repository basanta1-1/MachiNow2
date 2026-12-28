import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/restaurant.dart';
import 'restaurant_repository.dart';
import 'sample_restaurants.dart';

/// Keeps restaurants on this phone only, as JSON in shared preferences.
///
/// Used by the offline preview and the tests. The live app uses
/// [FirestoreRestaurantRepository].
class LocalRestaurantRepository implements RestaurantRepository {
  LocalRestaurantRepository(this._prefs, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const _storageKey = 'restaurants_v1';

  final SharedPreferences _prefs;
  final DateTime Function() _clock;
  final _controller = StreamController<List<Restaurant>>.broadcast();
  List<Restaurant>? _cache;

  @override
  Stream<List<Restaurant>> watchAll() async* {
    yield _load();
    yield* _controller.stream;
  }

  @override
  Future<void> upsert(Restaurant restaurant) async {
    final all = _load();
    final index = all.indexWhere((r) => r.id == restaurant.id);
    final next = index < 0
        ? [...all, restaurant]
        : [...all.take(index), restaurant, ...all.skip(index + 1)];
    await _save(next);
  }

  @override
  Future<void> update(Restaurant before, Restaurant after, {Set<String> always = const {}}) async {
    final saved = _load().where((r) => r.id == after.id).firstOrNull;
    if (saved == null) return upsert(after);
    final changes = changesBetween(before.toJson(), after.toJson(), always: always);
    await upsert(saved.withChanges(changes));
  }

  @override
  Future<void> confirm(Restaurant seen, DateTime at) async {
    final saved = await latest(seen.id);
    if (saved == null || !saved.hasSameStatusAs(seen)) throw const StatusChangedException();
    await upsert(saved.touched(at));
  }

  @override
  Future<Restaurant?> latest(String id) async => _load().where((r) => r.id == id).firstOrNull;

  @override
  Future<void> approve(Restaurant seen) async {
    final saved = _load().where((r) => r.id == seen.id).firstOrNull;
    if (saved == null || changesCheckedDetails(seen, saved)) throw const ShopChangedException();
    await upsert(saved.copyWith(review: ReviewStatus.approved, isVerified: true));
  }

  @override
  Future<void> remove(String id) async {
    await _save(_load().where((r) => r.id != id).toList());
  }

  @override
  Future<void> restoreSamples({String? keepId}) async {
    final own = _load().where((r) => r.id == keepId);
    await _save([...sampleRestaurants(_clock()), ...own]);
  }

  @override
  void dispose() => _controller.close();

  List<Restaurant> _load() {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = _prefs.getString(_storageKey);
    final loaded = raw == null ? sampleRestaurants(_clock()) : _decode(raw);
    _cache = List.unmodifiable(loaded);
    return _cache!;
  }

  /// Bad or old data never crashes the app: unreadable entries are skipped,
  /// and a completely unreadable list falls back to the samples.
  List<Restaurant> _decode(String raw) {
    try {
      final list = jsonDecode(raw);
      if (list is! List) return sampleRestaurants(_clock());
      final restaurants = <Restaurant>[];
      for (final item in list) {
        try {
          if (item is Map<String, Object?>) restaurants.add(Restaurant.fromJson(item));
        } catch (e) {
          // Any bad entry (wrong type, old format) is skipped, never fatal.
          debugPrint('Skipping unreadable restaurant: $e');
        }
      }
      return restaurants;
    } on FormatException catch (e) {
      debugPrint('Saved restaurants unreadable, using samples: $e');
      return sampleRestaurants(_clock());
    }
  }

  Future<void> _save(List<Restaurant> restaurants) async {
    _cache = List.unmodifiable(restaurants);
    _controller.add(_cache!);
    final json = jsonEncode([for (final r in restaurants) r.toJson()]);
    await _prefs.setString(_storageKey, json);
  }
}
