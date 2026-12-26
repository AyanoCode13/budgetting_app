import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/env.dart';
import '../data/auth/auth_client.dart';
import '../data/auth/auth_repository.dart';
import '../data/auth/token_storage.dart';
import '../data/neon/data_api_client.dart';
import '../data/premium/bank_repository.dart';
import '../data/premium/function_client.dart';
import '../data/premium/premium_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/income_category_repository.dart';
import '../data/repositories/income_repository.dart';
import '../data/repositories/saving_contribution_repository.dart';
import '../data/repositories/saving_goal_repository.dart';
import '../data/repositories/spend_transaction_repository.dart';
import '../data/backup/backup_repository.dart';
import '../data/backup/backup_service.dart';
import '../data/cache/entity_list_cache.dart';
import '../data/lock/app_lock_repository.dart';
import '../data/settings/settings_repository.dart';
import '../data/profile/avatar_store.dart';
import '../data/spend/receipt_scanner.dart';
import '../data/spend/receipt_store.dart';
import '../data/spend/spend_outbox.dart';

/// Model-layer dependency injection (repositories / clients).
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'Override sharedPreferencesProvider in main() after SharedPreferences.getInstance().',
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(sharedPreferencesProvider));
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final authClientProvider = Provider<AuthClient>((ref) {
  if (Env.neonAuthUrl.isEmpty) {
    throw StateError('Missing NEON_AUTH_URL dart-define.');
  }
  return AuthClient(baseUrl: Env.neonAuthUrl);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthRepository(
    authClient: ref.watch(authClientProvider),
    tokenStorage: tokenStorage,
    dataApiFactory: (refresh) => DataApiClient(
      baseUrl: Env.neonDataApiUrl,
      tokenStorage: tokenStorage,
      refreshJwt: refresh,
    ),
  );
});

final dataApiProvider = Provider<DataApiClient>((ref) {
  if (!Env.isConfigured) {
    throw StateError(
      'Missing NEON_DATA_API_URL / NEON_AUTH_URL dart-defines.',
    );
  }
  return ref.watch(authRepositoryProvider).dataApi;
});

final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  return IncomeRepository(ref.watch(dataApiProvider));
});

final incomeCategoryRepositoryProvider = Provider<IncomeCategoryRepository>((ref) {
  return IncomeCategoryRepository(ref.watch(dataApiProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(dataApiProvider));
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository(ref.watch(dataApiProvider));
});

final savingGoalRepositoryProvider = Provider<SavingGoalRepository>((ref) {
  return SavingGoalRepository(ref.watch(dataApiProvider));
});

final savingContributionRepositoryProvider =
    Provider<SavingContributionRepository>((ref) {
  return SavingContributionRepository(ref.watch(dataApiProvider));
});

final spendTransactionRepositoryProvider =
    Provider<SpendTransactionRepository>((ref) {
  return SpendTransactionRepository(ref.watch(dataApiProvider));
});

final functionClientProvider = Provider<FunctionClient>((ref) {
  return FunctionClient(
    baseUrl: Env.neonFunctionUrl,
    tokenStorage: ref.watch(tokenStorageProvider),
    refreshJwt: () => ref.read(authRepositoryProvider).refreshJwt(),
  );
});

final premiumRepositoryProvider = Provider<PremiumRepository>((ref) {
  return PremiumRepository(ref.watch(dataApiProvider));
});

final bankRepositoryProvider = Provider<BankRepository>((ref) {
  return BankRepository(ref.watch(dataApiProvider));
});

final spendOutboxProvider = Provider<SpendOutbox>((ref) {
  return SpendOutbox(ref.watch(sharedPreferencesProvider));
});

final receiptStoreProvider = Provider<ReceiptStore>((ref) {
  return ReceiptStore();
});

final avatarStoreProvider = Provider<AvatarStore>((ref) {
  return AvatarStore(prefs: ref.watch(sharedPreferencesProvider));
});

final receiptScannerProvider = Provider<ReceiptScanner>((ref) {
  return ReceiptScanner();
});

final entityListCacheProvider = Provider<EntityListCache>((ref) {
  return EntityListCache(ref.watch(sharedPreferencesProvider));
});

final appLockRepositoryProvider = Provider<AppLockRepository>((ref) {
  return AppLockRepository(prefs: ref.watch(sharedPreferencesProvider));
});

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return BackupRepository(ref.watch(dataApiProvider));
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    incomeCategories: ref.watch(incomeCategoryRepositoryProvider),
    categories: ref.watch(categoryRepositoryProvider),
    incomes: ref.watch(incomeRepositoryProvider),
    expenses: ref.watch(expenseRepositoryProvider),
    spend: ref.watch(spendTransactionRepositoryProvider),
    savingGoals: ref.watch(savingGoalRepositoryProvider),
    savingContributions: ref.watch(savingContributionRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    backupRepository: ref.watch(backupRepositoryProvider),
  );
});
