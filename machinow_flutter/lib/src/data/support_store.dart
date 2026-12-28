import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// What a help request is about.
enum SupportTopic { bug, account, myShop, idea, other }

/// A message from a user to the MachiNow team ("Report a problem").
class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.topic,
    required this.text,
    required this.contact,
    required this.role,
    required this.device,
    required this.appVersion,
    required this.createdAt,
  });

  static const maxText = 1000;
  static const maxContact = 100;

  final String id;
  final SupportTopic topic;
  final String text;

  /// Optional email or LINE ID so the team can answer.
  final String contact;

  /// 'customer' or 'owner', the platform and the app version: attached
  /// automatically so the team can reproduce problems.
  final String role;
  final String device;
  final String appVersion;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'topic': topic.name,
    'text': text,
    'contact': contact,
    'role': role,
    'device': device,
    'appVersion': appVersion,
    'createdAt': createdAt.toIso8601String(),
  };

  static SupportMessage? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final text = json['text'];
    final createdAt = DateTime.tryParse('${json['createdAt']}');
    if (id is! String || text is! String || createdAt == null) return null;
    String read(String key, int max) {
      final value = json[key];
      final t = value is String ? value.trim() : '';
      return t.length > max ? t.substring(0, max) : t;
    }

    return SupportMessage(
      id: id,
      topic: SupportTopic.values.asNameMap()[json['topic']] ?? SupportTopic.other,
      text: read('text', maxText),
      contact: read('contact', maxContact),
      role: read('role', 20),
      device: read('device', 40),
      appVersion: read('appVersion', 20),
      createdAt: createdAt,
    );
  }
}

/// Help requests kept on this phone (offline preview). The live app sends them
/// to the admin-only `support` collection, see [FirestoreSupportStore].
class SupportStore {
  SupportStore(this._prefs);

  static const _key = 'support_messages';
  static const maxMessages = 100;

  final SharedPreferences _prefs;

  /// Fires when messages arrive from somewhere else (the live server).
  Stream<void> get changes => const Stream.empty();

  List<SupportMessage> get all {
    final raw = _prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded.map(SupportMessage.fromJson).whereType<SupportMessage>().toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on FormatException {
      return const [];
    }
  }

  Future<void> add(SupportMessage message) async {
    await _save([message, ...all].take(maxMessages));
  }

  Future<void> remove(String id) => _save(all.where((m) => m.id != id));

  Future<void> _save(Iterable<SupportMessage> next) async {
    await _prefs.setString(_key, jsonEncode([for (final m in next) m.toJson()]));
  }
}
