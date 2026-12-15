import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'entity_list_cache.dart';

/// Network-first list load with SharedPreferences snapshot fallback.
Future<List<T>> loadCachedList<T>({
  required Future<List<T>> Function() fetch,
  required EntityListSnapshot<T>? Function() loadSnapshot,
  required Future<void> Function(List<T> items) saveSnapshot,
}) async {
  try {
    final remote = await fetch();
    await saveSnapshot(remote);
    return remote;
  } catch (_) {
    final snapshot = loadSnapshot();
    if (snapshot != null && snapshot.items.isNotEmpty) {
      return snapshot.items;
    }
    rethrow;
  }
}

/// Keeps the provider alive across tab switches and refreshes after [ttl].
void keepAliveWithSoftTtl(
  Ref ref, {
  Duration ttl = EntityListCache.softTtl,
}) {
  ref.keepAlive();
  final timer = Timer(ttl, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
}
