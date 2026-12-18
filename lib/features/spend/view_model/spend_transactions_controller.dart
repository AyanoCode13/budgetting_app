import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../di/providers.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/spend_transaction.dart';

class SpendTransactionsState {
  const SpendTransactionsState({
    this.transactions = const [],
    this.pendingIds = const {},
    this.isLoading = true,
    this.error,
    this.syncError,
  });

  final List<SpendTransaction> transactions;
  final Set<String> pendingIds;
  final bool isLoading;
  final Object? error;
  final String? syncError;

  bool isPending(String id) => pendingIds.contains(id);

  AsyncValue<List<SpendTransaction>> get asAsync {
    if (isLoading && transactions.isEmpty) {
      return const AsyncValue.loading();
    }
    if (error != null && transactions.isEmpty) {
      return AsyncValue.error(error!, StackTrace.current);
    }
    return AsyncValue.data(transactions);
  }

  SpendTransactionsState copyWith({
    List<SpendTransaction>? transactions,
    Set<String>? pendingIds,
    bool? isLoading,
    Object? error,
    bool clearError = false,
    String? syncError,
    bool clearSyncError = false,
  }) {
    return SpendTransactionsState(
      transactions: transactions ?? this.transactions,
      pendingIds: pendingIds ?? this.pendingIds,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      syncError: clearSyncError ? null : (syncError ?? this.syncError),
    );
  }
}

final spendTransactionsControllerProvider = StateNotifierProvider<
    SpendTransactionsController, SpendTransactionsState>((ref) {
  return SpendTransactionsController(ref);
});

/// Compatibility AsyncValue view used by home/list rebuilds.
final spendTransactionsModelProvider =
    Provider<AsyncValue<List<SpendTransaction>>>((ref) {
  return ref.watch(spendTransactionsControllerProvider).asAsync;
});

class SpendTransactionsController
    extends StateNotifier<SpendTransactionsState> {
  SpendTransactionsController(this._ref)
      : super(const SpendTransactionsState()) {
    _load();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (_hasNetwork(results)) {
        unawaited(syncOutbox());
      }
    });
  }

  final Ref _ref;
  final _uuid = const Uuid();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _syncing = false;

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  static bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<void> refresh() => _load();

  Future<void> _load() async {
    if (!mounted) return;
    state = state.copyWith(isLoading: true, clearError: true);
    final outbox = _ref.read(spendOutboxProvider);
    final pending = await outbox.listPending();
    final pendingIds = pending.map((t) => t.id).toSet();

    try {
      final remote = await _ref.read(spendTransactionRepositoryProvider).list();
      if (!mounted) return;
      await outbox.saveSnapshot(remote);
      if (!mounted) return;
      state = state.copyWith(
        transactions: _merge(remote, pending),
        pendingIds: pendingIds,
        isLoading: false,
        clearError: true,
      );
      unawaited(syncOutbox());
    } catch (e) {
      if (!mounted) return;
      final snapshot = await outbox.loadSnapshot();
      if (!mounted) return;
      if (snapshot.isEmpty && pending.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          error: e,
          transactions: const [],
          pendingIds: pendingIds,
        );
      } else {
        state = state.copyWith(
          transactions: _merge(snapshot, pending),
          pendingIds: pendingIds,
          isLoading: false,
          clearError: true,
        );
      }
    }
  }

  List<SpendTransaction> _merge(
    List<SpendTransaction> base,
    List<SpendTransaction> pending,
  ) {
    final byId = {for (final tx in base) tx.id: tx};
    for (final tx in pending) {
      byId[tx.id] = tx;
    }
    final merged = byId.values.toList()
      ..sort((a, b) {
        final byDate = b.spentOn.compareTo(a.spentOn);
        if (byDate != 0) return byDate;
        return b.id.compareTo(a.id);
      });
    return merged;
  }

  /// Optimistic create; dismiss UI immediately. Sync runs in background.
  Future<bool> logSpend({
    required String categoryId,
    required double amount,
    required DateTime spentOn,
    String? expenseId,
    String? notes,
    String? receiptPath,
  }) async {
    final id = _uuid.v4();
    final local = SpendTransaction(
      id: id,
      userId: '',
      categoryId: categoryId,
      amount: amount,
      spentOn: DateTime(spentOn.year, spentOn.month, spentOn.day),
      expenseId: expenseId,
      notes: notes,
      receiptPath: receiptPath,
    );

    final outbox = _ref.read(spendOutboxProvider);
    await outbox.enqueue(local);

    final pendingIds = {...state.pendingIds, id};
    state = state.copyWith(
      transactions: _merge(state.transactions, [local]),
      pendingIds: pendingIds,
      isLoading: false,
      clearError: true,
      clearSyncError: true,
    );

    unawaited(syncOutbox());
    return true;
  }

  Future<bool> markExpensePaid(Expense expense, DateTime dueDate) {
    return logSpend(
      categoryId: expense.categoryId,
      amount: expense.amount,
      spentOn: dueDate,
      expenseId: expense.id,
    );
  }

  Future<void> update(
    SpendTransaction transaction, {
    String? previousReceiptPath,
  }) async {
    await _ref.read(spendTransactionRepositoryProvider).update(transaction);
    final oldPath = previousReceiptPath;
    if (oldPath != null &&
        oldPath.isNotEmpty &&
        oldPath != transaction.receiptPath) {
      await _ref.read(receiptStoreProvider).delete(oldPath);
    }
    await refresh();
  }

  Future<void> delete(String id, {bool deleteReceiptFile = false}) async {
    SpendTransaction? existing;
    for (final tx in state.transactions) {
      if (tx.id == id) {
        existing = tx;
        break;
      }
    }

    if (state.pendingIds.contains(id)) {
      await _ref.read(spendOutboxProvider).remove(id);
      final next = state.transactions.where((t) => t.id != id).toList();
      final pendingIds = {...state.pendingIds}..remove(id);
      state = state.copyWith(transactions: next, pendingIds: pendingIds);
    } else {
      await _ref.read(spendTransactionRepositoryProvider).delete(id);
      await refresh();
    }

    if (deleteReceiptFile && existing?.receiptPath != null) {
      await _ref.read(receiptStoreProvider).delete(existing!.receiptPath);
    }
  }

  /// Deletes local receipt files and clears [receipt_path] on matching spends.
  Future<void> deleteReceiptFiles(List<String> relativePaths) async {
    if (relativePaths.isEmpty) return;
    final store = _ref.read(receiptStoreProvider);
    final repo = _ref.read(spendTransactionRepositoryProvider);
    final pathSet = relativePaths.toSet();
    for (final path in pathSet) {
      await store.delete(path);
    }
    for (final tx in state.transactions) {
      final path = tx.receiptPath;
      if (path == null || !pathSet.contains(path)) continue;
      try {
        await repo.update(tx.copyWith(clearReceiptPath: true));
      } catch (_) {
        // Image already removed; DB clear is best-effort.
      }
    }
    await refresh();
  }

  /// Restores a deleted spend row (outbox re-enqueue if [wasPending]).
  Future<void> restore(
    SpendTransaction transaction, {
    required bool wasPending,
  }) async {
    if (wasPending) {
      final outbox = _ref.read(spendOutboxProvider);
      await outbox.enqueue(transaction);
      final pendingIds = {...state.pendingIds, transaction.id};
      state = state.copyWith(
        transactions: _merge(state.transactions, [transaction]),
        pendingIds: pendingIds,
        clearError: true,
        clearSyncError: true,
      );
      unawaited(syncOutbox());
      return;
    }
    await _ref.read(spendTransactionRepositoryProvider).restore(transaction);
    await refresh();
  }

  Future<void> syncOutbox() async {
    if (_syncing || !mounted) return;
    _syncing = true;
    try {
      final results = await Connectivity().checkConnectivity();
      if (!_hasNetwork(results) || !mounted) return;

      final outbox = _ref.read(spendOutboxProvider);
      final pending = await outbox.listPending();
      if (pending.isEmpty || !mounted) return;

      final repo = _ref.read(spendTransactionRepositoryProvider);
      var failed = false;
      String? lastError;

      for (final tx in pending) {
        if (!mounted) return;
        try {
          await repo.create(
            id: tx.id,
            categoryId: tx.categoryId,
            amount: tx.amount,
            spentOn: tx.spentOn,
            expenseId: tx.expenseId,
            notes: tx.notes,
            receiptPath: tx.receiptPath,
          );
          await outbox.remove(tx.id);
        } catch (e) {
          failed = true;
          lastError = e.toString();
          // Keep remaining items; stop if auth/network likely broken.
          break;
        }
      }

      if (!mounted) return;
      final stillPending = await outbox.listPending();
      final pendingIds = stillPending.map((t) => t.id).toSet();

      try {
        final remote = await repo.list();
        if (!mounted) return;
        await outbox.saveSnapshot(remote);
        if (!mounted) return;
        state = state.copyWith(
          transactions: _merge(remote, stillPending),
          pendingIds: pendingIds,
          isLoading: false,
          clearError: true,
          syncError: failed ? lastError : null,
          clearSyncError: !failed,
        );
      } catch (_) {
        if (!mounted) return;
        state = state.copyWith(
          transactions: _merge(state.transactions, stillPending),
          pendingIds: pendingIds,
          syncError: failed ? lastError : null,
          clearSyncError: !failed,
        );
      }
    } finally {
      _syncing = false;
    }
  }

  void clearSyncError() {
    state = state.copyWith(clearSyncError: true);
  }
}
