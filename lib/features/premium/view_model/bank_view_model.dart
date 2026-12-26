import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../config/env.dart';
import '../../../di/providers.dart';
import '../../../domain/models/bank_account.dart';
import '../../../domain/models/bank_connection.dart';
import '../../../domain/models/bank_institution.dart';
import '../../../domain/models/bank_transaction.dart';
import '../../../domain/models/category.dart';
import '../../home/view_model/home_view_model.dart';
import '../../spend/view_model/spend_transactions_controller.dart';
import '../view/checkout_return_url.dart';
import '../view/open_external_url.dart';
import '../view/premium_messages.dart';
import 'premium_view_model.dart';

const _pendingRequisitionKey = 'pending_bank_requisition_id';

class BankUiState {
  const BankUiState({
    this.connections = const [],
    this.accounts = const [],
    this.inbox = const [],
    this.institutions = const [],
    this.country = 'RO',
    this.isLoading = true,
    this.isBusy = false,
    this.errorMessage,
    this.infoMessage,
    this.selectedCategories = const {},
  });

  final List<BankConnection> connections;
  final List<LinkedBankAccount> accounts;
  final List<BankInboxTransaction> inbox;
  final List<BankInstitution> institutions;
  final String country;
  final bool isLoading;
  final bool isBusy;
  final String? errorMessage;
  final String? infoMessage;
  final Map<String, String> selectedCategories;

  BankUiState copyWith({
    List<BankConnection>? connections,
    List<LinkedBankAccount>? accounts,
    List<BankInboxTransaction>? inbox,
    List<BankInstitution>? institutions,
    String? country,
    bool? isLoading,
    bool? isBusy,
    String? errorMessage,
    String? infoMessage,
    Map<String, String>? selectedCategories,
    bool clearError = false,
    bool clearInfo = false,
  }) {
    return BankUiState(
      connections: connections ?? this.connections,
      accounts: accounts ?? this.accounts,
      inbox: inbox ?? this.inbox,
      institutions: institutions ?? this.institutions,
      country: country ?? this.country,
      isLoading: isLoading ?? this.isLoading,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
      selectedCategories: selectedCategories ?? this.selectedCategories,
    );
  }
}

final bankViewModelProvider = StateNotifierProvider<BankViewModel, BankUiState>(
  (ref) {
    return BankViewModel(ref);
  },
);

class BankViewModel extends StateNotifier<BankUiState> {
  BankViewModel(this._ref) : super(const BankUiState()) {
    refresh();
  }

  final Ref _ref;

  SharedPreferences get _prefs => _ref.read(sharedPreferencesProvider);

  Future<void> refresh() async {
    if (!_ref.read(premiumViewModelProvider).isPremium) {
      state = state.copyWith(isLoading: false, clearError: true);
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await completePendingCallback();
      final repo = _ref.read(bankRepositoryProvider);
      final connections = await repo.listConnections();
      final accounts = await repo.listAccounts();
      final inbox = await repo.listPendingInbox();
      if (!mounted) return;
      final selected = Map<String, String>.from(state.selectedCategories);
      for (final tx in inbox) {
        final suggested = tx.categoryId;
        if (suggested != null && suggested.isNotEmpty) {
          selected.putIfAbsent(tx.id, () => suggested);
        }
      }
      state = state.copyWith(
        connections: connections,
        accounts: accounts,
        inbox: inbox,
        selectedCategories: selected,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: premiumErrorCode(e),
      );
    }
  }

  Future<void> loadInstitutions({String? country}) async {
    if (!_ref.read(premiumViewModelProvider).isPremium) {
      return;
    }
    final nextCountry = country ?? state.country;
    state = state.copyWith(
      country: nextCountry,
      isBusy: true,
      clearError: true,
    );
    try {
      if (!Env.isFunctionConfigured) {
        throw StateError('function_not_configured');
      }
      final institutions = await _ref
          .read(functionClientProvider)
          .listInstitutions(country: nextCountry);
      if (!mounted) return;
      state = state.copyWith(
        institutions: institutions,
        isBusy: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isBusy: false, errorMessage: premiumErrorCode(e));
    }
  }

  Future<bool> connectInstitution(BankInstitution institution) async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      if (!Env.isFunctionConfigured) {
        throw StateError('function_not_configured');
      }
      final session = await _ref
          .read(functionClientProvider)
          .connectBank(
            institutionId: institution.id,
            redirectUrl: currentAppReturnUrl(),
          );
      final requisitionId = session.requisitionId;
      if (requisitionId != null && requisitionId.isNotEmpty) {
        await _prefs.setString(_pendingRequisitionKey, requisitionId);
      }
      final opened = await openExternalUrl(session.redirectUrl);
      if (!mounted) return opened;
      state = state.copyWith(
        isBusy: false,
        infoMessage: opened ? 'connect_opened' : null,
        errorMessage: opened ? null : 'checkout_open_failed',
        clearError: opened,
      );
      return opened;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(isBusy: false, errorMessage: premiumErrorCode(e));
      return false;
    }
  }

  Future<void> completePendingCallback() async {
    final requisitionId = _prefs.getString(_pendingRequisitionKey);
    if (requisitionId == null || requisitionId.isEmpty) return;
    if (!Env.isFunctionConfigured) return;
    try {
      await _ref
          .read(functionClientProvider)
          .completeBankCallback(requisitionId: requisitionId);
      await _prefs.remove(_pendingRequisitionKey);
    } catch (_) {
      // SCA may still be in progress; keep the pending requisition.
    }
  }

  Future<void> sync() async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      if (!Env.isFunctionConfigured) {
        throw StateError('function_not_configured');
      }
      await completePendingCallback();
      await _ref.read(functionClientProvider).syncBanks();
      await refresh();
      if (!mounted) return;
      state = state.copyWith(isBusy: false, infoMessage: 'sync_done');
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isBusy: false, errorMessage: premiumErrorCode(e));
    }
  }

  Future<void> selectCategory(String transactionId, String categoryId) async {
    final next = Map<String, String>.from(state.selectedCategories)
      ..[transactionId] = categoryId;
    state = state.copyWith(
      selectedCategories: next,
      clearError: true,
      clearInfo: true,
    );
    try {
      if (!Env.isFunctionConfigured) {
        throw StateError('function_not_configured');
      }
      await _ref
          .read(functionClientProvider)
          .updateTransactionCategory(id: transactionId, categoryId: categoryId);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(errorMessage: premiumErrorCode(e));
    }
  }

  String? categoryFor(BankInboxTransaction tx) {
    return state.selectedCategories[tx.id] ?? tx.categoryId;
  }

  Future<bool> confirm(BankInboxTransaction tx) async {
    if (!tx.isDebit) {
      state = state.copyWith(errorMessage: 'credit_stays_in_inbox');
      return false;
    }
    final categoryId = categoryFor(tx);
    if (categoryId == null || categoryId.isEmpty) {
      state = state.copyWith(errorMessage: 'pick_category');
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      if (!Env.isFunctionConfigured) {
        throw StateError('function_not_configured');
      }
      await _ref
          .read(functionClientProvider)
          .confirmTransaction(id: tx.id, categoryId: categoryId);
      await _ref.read(spendTransactionsControllerProvider.notifier).refresh();
      await refresh();
      if (!mounted) return true;
      state = state.copyWith(isBusy: false, infoMessage: 'confirmed');
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(isBusy: false, errorMessage: premiumErrorCode(e));
      return false;
    }
  }

  Future<bool> ignore(BankInboxTransaction tx) async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      if (!Env.isFunctionConfigured) {
        throw StateError('function_not_configured');
      }
      await _ref.read(functionClientProvider).ignoreTransaction(id: tx.id);
      await refresh();
      if (!mounted) return true;
      state = state.copyWith(isBusy: false, infoMessage: 'ignored');
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(isBusy: false, errorMessage: premiumErrorCode(e));
      return false;
    }
  }

  List<BudgetCategory> categories() {
    return _ref.read(categoriesModelProvider).asData?.value ?? const [];
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }
}
