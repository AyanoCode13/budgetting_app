import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/env.dart';
import '../data/auth/auth_client.dart';
import '../data/auth/auth_repository.dart';
import '../data/auth/token_storage.dart';
import '../data/neon/data_api_client.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/income_category_repository.dart';
import '../data/repositories/income_repository.dart';
import '../data/repositories/saving_goal_repository.dart';
import '../data/repositories/spend_transaction_repository.dart';
import '../data/settings/settings_repository.dart';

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

final spendTransactionRepositoryProvider =
    Provider<SpendTransactionRepository>((ref) {
  return SpendTransactionRepository(ref.watch(dataApiProvider));
});
