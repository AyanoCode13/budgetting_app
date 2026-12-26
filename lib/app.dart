import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'domain/supported_locales.dart';
import 'features/auth/view/login_view.dart';
import 'features/auth/view_model/auth_view_model.dart';
import 'features/categories/view/categories_view.dart';
import 'features/expenses/view/expenses_view.dart';
import 'features/home/view/home_view.dart';
import 'features/income/view/income_view.dart';
import 'features/income_categories/view/income_categories_view.dart';
import 'features/lock/view/app_lock_gate.dart';
import 'features/premium/view/bank_connect_view.dart';
import 'features/premium/view/bank_hub_view.dart';
import 'features/premium/view/bank_inbox_view.dart';
import 'features/profile/view/profile_view.dart';
import 'features/savings/view/savings_view.dart';
import 'features/settings/view/settings_view.dart';
import 'features/settings/view_model/settings_view_model.dart';
import 'features/shell/app_shell.dart';
import 'features/spend/view/spend_view.dart';
import 'l10n/app_localizations.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    refreshListenable: _AuthRouterListenable(ref),
    redirect: (context, state) {
      final auth = ref.read(authViewModelProvider);
      final loggingIn = state.matchedLocation == '/login';
      final user = auth.valueOrNull;

      // Stay on the requested route while the session restores so deep links
      // such as /banks survive a reload. Signed-out users still go to login.
      if (auth.isLoading) return null;
      if (user == null) {
        return loggingIn ? null : '/login';
      }
      if (loggingIn) return '/home';
      if (state.matchedLocation == '/more') return '/profile';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/categories',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CategoriesView(),
      ),
      GoRoute(
        path: '/income-categories',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const IncomeCategoriesView(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsView(),
      ),
      GoRoute(
        path: '/savings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SavingsView(),
      ),
      GoRoute(
        path: '/spend',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SpendView(),
      ),
      GoRoute(
        path: '/banks',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BankHubView(),
      ),
      GoRoute(
        path: '/banks/connect',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BankConnectView(),
      ),
      GoRoute(
        path: '/banks/inbox',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BankInboxView(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/expenses',
                builder: (context, state) => const ExpensesView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/income',
                builder: (context, state) => const IncomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _AuthRouterListenable extends ChangeNotifier {
  _AuthRouterListenable(this._ref) {
    _ref.listen(authViewModelProvider, (_, _) => notifyListeners());
  }

  final Ref _ref;
}

class BudgetApp extends ConsumerWidget {
  const BudgetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final settings = ref.watch(settingsViewModelProvider);

    const seed = Color(0xFF1F6F5F);
    const inputRadius = 14.0;
    InputDecorationTheme inputTheme(ColorScheme scheme) {
      final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(inputRadius),
        borderSide: BorderSide(color: scheme.outlineVariant),
      );
      return InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: scheme.error),
        ),
      );
    }

    final lightScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: ThemeData(
        colorScheme: lightScheme,
        useMaterial3: true,
        inputDecorationTheme: inputTheme(lightScheme),
      ),
      darkTheme: ThemeData(
        colorScheme: darkScheme,
        useMaterial3: true,
        inputDecorationTheme: inputTheme(darkScheme),
      ),
      themeMode: settings.themeMode,
      locale: settings.materialLocale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => AppLockGate(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
