import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class HiveService {
  static const String bookmarksBoxName = 'bookmarks';
  static const String kuralCacheBoxName = 'kural_cache';
  static const String taxonomyCacheBoxName = 'taxonomy_cache';
  static const String settingsBoxName = 'settings';

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(bookmarksBoxName),
      Hive.openBox<String>(kuralCacheBoxName),
      Hive.openBox<String>(taxonomyCacheBoxName),
      Hive.openBox<String>(settingsBoxName),
    ]);
    _initialized = true;
  }

  Box<String> _box(String boxName) => Hive.box<String>(boxName);

  bool containsKey(String boxName, String key) {
    return _box(boxName).containsKey(key);
  }

  String? getString(String boxName, String key) {
    return _box(boxName).get(key);
  }

  Future<void> putString(String boxName, String key, String value) async {
    await _box(boxName).put(key, value);
  }

  Map<String, dynamic>? getJsonMap(String boxName, String key) {
    final raw = getString(boxName, key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return null;
  }

  Future<void> putJson(String boxName, String key, Object value) async {
    await putString(boxName, key, jsonEncode(value));
  }

  List<Map<String, dynamic>>? getJsonList(String boxName, String key) {
    final raw = getString(boxName, key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return null;
  }

  List<Map<String, dynamic>> getAllJsonMaps(String boxName) {
    final values = _box(boxName).values;
    final result = <Map<String, dynamic>>[];
    for (final raw in values) {
      if (raw.isEmpty) continue;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        result.add(decoded);
      } else if (decoded is Map) {
        result.add(Map<String, dynamic>.from(decoded));
      }
    }
    return result;
  }

  Future<void> delete(String boxName, String key) async {
    await _box(boxName).delete(key);
  }

  Future<void> clearBox(String boxName) async {
    await _box(boxName).clear();
  }
}

final hiveServiceProvider = Provider<HiveService>((ref) => HiveService());
