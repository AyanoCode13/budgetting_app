import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/env.dart';
import '../data/auth/auth_client.dart';
import '../data/auth/auth_repository.dart';
import '../data/auth/token_storage.dart';
import '../data/neon/data_api_client.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/income_repository.dart';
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

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!Env.isConfigured) {
    throw StateError(
      'Missing NEON_DATA_API_URL / NEON_AUTH_URL dart-defines.',
    );
  }

  final storage = ref.watch(tokenStorageProvider);
  final authClient = AuthClient(baseUrl: Env.neonAuthUrl);

  return AuthRepository(
    authClient: authClient,
    tokenStorage: storage,
    dataApiFactory: (refresh) => DataApiClient(
      baseUrl: Env.neonDataApiUrl,
      tokenStorage: storage,
      refreshJwt: refresh,
    ),
  );
});

final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  return IncomeRepository(auth.dataApi);
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  return CategoryRepository(auth.dataApi);
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  return ExpenseRepository(auth.dataApi);
});
