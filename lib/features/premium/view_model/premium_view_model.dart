import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../config/env.dart';
import '../../../di/providers.dart';
import '../../../domain/models/bank_models.dart';
import '../../../domain/models/category.dart';
import '../../home/view_model/home_view_model.dart';
import '../../spend/view_model/spend_transactions_controller.dart';

class PremiumUiState {
  const PremiumUiState({
    this.status = const AsyncValue.loading(),
    this.connections = const [],
    this.accounts = const [],
    this.inbox = const [],
    this.institutions = const [],
    this.categories = const [],
    this.pendingConnectionId,
    this.busy = false,
    this.message,
  });

  final AsyncValue<PremiumStatus> status;
  final List<BankConnection> connections;
  final List<BankAccount> accounts;
  final List<BankInboxTransaction> inbox;
  final List<BankInstitution> institutions;
  final List<BudgetCategory> categories;
  final String? pendingConnectionId;
  final bool busy;
  final String? message;

  bool get isPremium => status.asData?.value.active ?? false;

  PremiumUiState copyWith({
    AsyncValue<PremiumStatus>? status,
    List<BankConnection>? connections,
    List<BankAccount>? accounts,
    List<BankInboxTransaction>? inbox,
    List<BankInstitution>? institutions,
    List<BudgetCategory>? categories,
    String? pendingConnectionId,
    bool clearPendingConnection = false,
    bool? busy,
    String? message,
    bool clearMessage = false,
  }) {
    return PremiumUiState(
      status: status ?? this.status,
      connections: connections ?? this.connections,
      accounts: accounts ?? this.accounts,
      inbox: inbox ?? this.inbox,
      institutions: institutions ?? this.institutions,
      categories: categories ?? this.categories,
      pendingConnectionId: clearPendingConnection
          ? null
          : (pendingConnectionId ?? this.pendingConnectionId),
      busy: busy ?? this.busy,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

final premiumViewModelProvider =
    StateNotifierProvider<PremiumViewModel, PremiumUiState>((ref) {
  return PremiumViewModel(ref);
});

class PremiumViewModel extends StateNotifier<PremiumUiState> {
  PremiumViewModel(this._ref) : super(const PremiumUiState()) {
    refresh();
  }

  final Ref _ref;

  Future<void> refresh() async {
    if (!Env.isPremiumApiConfigured) {
      state = state.copyWith(
        status: AsyncValue.data(PremiumStatus.free()),
        message: 'missing-function-url',
      );
      return;
    }
    state = state.copyWith(status: const AsyncValue.loading(), clearMessage: true);
    try {
      final repo = _ref.read(premiumRepositoryProvider);
      final status = await repo.status();
      var connections = const <BankConnection>[];
      var accounts = const <BankAccount>[];
      var inbox = const <BankInboxTransaction>[];
      var categories = const <BudgetCategory>[];
      if (status.active) {
        connections = await repo.connections();
        accounts = await repo.accounts();
        inbox = await repo.pendingInbox();
        categories = await _ref.read(categoryRepositoryProvider).list();
      }
      state = state.copyWith(
        status: AsyncValue.data(status),
        connections: connections,
        accounts: accounts,
        inbox: inbox,
        categories: categories,
      );
    } catch (e, st) {
      state = state.copyWith(status: AsyncValue.error(e, st));
    }
  }

  Future<void> startCheckout() async {
    await _openUrl(() => _ref.read(premiumRepositoryProvider).checkoutUrl());
  }

  Future<void> openPortal() async {
    await _openUrl(() => _ref.read(premiumRepositoryProvider).portalUrl());
  }

  Future<void> loadInstitutions() async {
    await _run(() async {
      final institutions =
          await _ref.read(premiumRepositoryProvider).institutions();
      state = state.copyWith(institutions: institutions);
    });
  }

  Future<void> connectInstitution(BankInstitution institution) async {
    await _run(() async {
      final result = await _ref.read(premiumRepositoryProvider).connect(
            institutionId: institution.id,
            institutionName: institution.name,
          );
      state = state.copyWith(pendingConnectionId: result.connectionId);
      await _launch(result.url);
    });
  }

  Future<void> finishLinking() async {
    final connectionId = state.pendingConnectionId;
    if (connectionId == null) return;
    await _run(() async {
      await _ref.read(premiumRepositoryProvider).finishLink(connectionId);
      state = state.copyWith(clearPendingConnection: true);
      await refresh();
    });
  }

  Future<void> sync() async {
    await _run(() async {
      await _ref.read(premiumRepositoryProvider).sync();
      await refresh();
    });
  }

  Future<void> confirm(BankInboxTransaction tx, {String? categoryId}) async {
    await _run(() async {
      await _ref.read(premiumRepositoryProvider).confirm(
            tx.id,
            categoryId: categoryId ?? tx.suggestedCategoryId,
          );
      await _ref.read(spendTransactionsControllerProvider.notifier).refresh();
      _ref.invalidate(homeViewModelProvider);
      await refresh();
    });
  }

  Future<void> ignore(BankInboxTransaction tx) async {
    await _run(() async {
      await _ref.read(premiumRepositoryProvider).ignore(tx.id);
      await refresh();
    });
  }

  Future<void> _openUrl(Future<String> Function() load) async {
    await _run(() async {
      final url = await load();
      await _launch(url);
    });
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      throw StateError('Could not open $url');
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    state = state.copyWith(busy: true, clearMessage: true);
    try {
      await action();
      state = state.copyWith(busy: false);
    } catch (e) {
      state = state.copyWith(busy: false, message: e.toString());
    }
  }
}
