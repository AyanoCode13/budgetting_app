import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Prefs keys for last-known entity list snapshots.
abstract final class EntityCacheKeys {
  static const incomes = 'cache_incomes';
  static const categories = 'cache_categories';
  static const incomeCategories = 'cache_income_categories';
  static const expenses = 'cache_expenses';
  static const savingGoals = 'cache_saving_goals';
  static const savingContributions = 'cache_saving_contributions';

  static const all = <String>[
    incomes,
    categories,
    incomeCategories,
    expenses,
    savingGoals,
    savingContributions,
  ];
}

class EntityListSnapshot<T> {
  const EntityListSnapshot({
    required this.items,
    required this.fetchedAt,
  });

  final List<T> items;
  final DateTime fetchedAt;

  bool isFresh(Duration ttl, [DateTime? now]) {
    final reference = now ?? DateTime.now();
    return reference.difference(fetchedAt) <= ttl;
  }
}

/// SharedPreferences JSON list snapshots with fetchedAt for soft TTL.
class EntityListCache {
  EntityListCache(this._prefs);

  static const softTtl = Duration(minutes: 5);

  final SharedPreferences _prefs;

  EntityListSnapshot<T>? load<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final map = Map<String, dynamic>.from(decoded);
      final fetchedRaw = map['fetched_at'] as String?;
      final itemsRaw = map['items'];
      if (fetchedRaw == null || itemsRaw is! List) return null;
      final items = itemsRaw
          .whereType<Map>()
          .map((e) => fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return EntityListSnapshot(
        items: items,
        fetchedAt: DateTime.parse(fetchedRaw),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save<T>(
    String key,
    List<T> items,
    Map<String, dynamic> Function(T) toJson, {
    DateTime? fetchedAt,
  }) {
    final payload = {
      'fetched_at': (fetchedAt ?? DateTime.now().toUtc()).toIso8601String(),
      'items': items.map(toJson).toList(),
    };
    return _prefs.setString(key, jsonEncode(payload));
  }

  Future<void> clear(String key) => _prefs.remove(key);

  Future<void> clearAll() async {
    for (final key in EntityCacheKeys.all) {
      await clear(key);
    }
  }
}
