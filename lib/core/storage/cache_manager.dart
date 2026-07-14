import 'dart:convert';

import 'package:hive_ce/hive.dart';

class CacheEntry {
  const CacheEntry({required this.data, required this.savedAt});

  final List<Map<String, dynamic>> data;
  final DateTime savedAt;

  bool isFresh(Duration maxAge) => DateTime.now().difference(savedAt) < maxAge;
}

class CacheManager {
  CacheManager(this._box);

  final Box<String> _box;

  Future<void> writeList(String key, List<Map<String, dynamic>> data) async {
    await _box.put(
      key,
      jsonEncode({'savedAt': DateTime.now().toIso8601String(), 'data': data}),
    );
  }

  CacheEntry? readList(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final items = (decoded['data'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      return CacheEntry(
        data: items,
        savedAt: DateTime.parse(decoded['savedAt'] as String),
      );
    } on Object {
      _box.delete(key);
      return null;
    }
  }
}
