import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/spend_transaction.dart';

const _pendingKey = 'pending_spend_creates';
const _snapshotKey = 'spend_transactions_snapshot';

/// SharedPreferences outbox + last successful spend list snapshot.
class SpendOutbox {
  SpendOutbox(this._prefs);

  final SharedPreferences _prefs;

  Future<List<SpendTransaction>> listPending() async {
    return _decodeList(_prefs.getString(_pendingKey));
  }

  Future<void> enqueue(SpendTransaction transaction) async {
    final pending = await listPending();
    pending.removeWhere((t) => t.id == transaction.id);
    pending.add(transaction);
    await _prefs.setString(_pendingKey, _encodeList(pending));
  }

  Future<void> remove(String id) async {
    final pending = await listPending();
    pending.removeWhere((t) => t.id == id);
    await _prefs.setString(_pendingKey, _encodeList(pending));
  }

  Future<List<SpendTransaction>> loadSnapshot() async {
    return _decodeList(_prefs.getString(_snapshotKey));
  }

  Future<void> saveSnapshot(List<SpendTransaction> transactions) async {
    await _prefs.setString(_snapshotKey, _encodeList(transactions));
  }

  static String _encodeList(List<SpendTransaction> items) {
    return jsonEncode(items.map(_toJson).toList());
  }

  static List<SpendTransaction> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((e) => SpendTransaction.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Map<String, dynamic> _toJson(SpendTransaction tx) => tx.toCacheJson();
}
