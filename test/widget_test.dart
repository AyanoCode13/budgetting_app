import 'package:budget_planner/app.dart';
import 'package:budget_planner/di/providers.dart';
import 'package:budget_planner/features/auth/view_model/auth_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('opens login when signed out', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authViewModelProvider.overrideWith(
            (ref) => _SignedOutAuthViewModel(ref),
          ),
        ],
        child: const BudgetApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}

class _SignedOutAuthViewModel extends AuthViewModel {
  _SignedOutAuthViewModel(super.ref) : super(restoreOnStart: false) {
    state = const AsyncValue.data(null);
  }
}
