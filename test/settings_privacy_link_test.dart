import 'package:budget_planner/di/providers.dart';
import 'package:budget_planner/features/auth/view_model/auth_view_model.dart';
import 'package:budget_planner/features/settings/view/settings_view.dart';
import 'package:budget_planner/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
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
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows a localized privacy policy row', (tester) async {
    await pumpSettings(tester);
    await tester.scrollUntilVisible(find.text('Privacy policy'), 200);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(
      SettingsView.privacyPolicyUrl,
      'https://ayanocode13.github.io/budgetting_app/privacy.html',
    );
  });

  testWidgets('uses Romanian, French, and German labels', (tester) async {
    await pumpSettings(tester, locale: const Locale('ro'));
    await tester.scrollUntilVisible(
      find.text('Politica de confidențialitate'),
      200,
    );
    expect(find.text('Politica de confidențialitate'), findsOneWidget);

    await pumpSettings(tester, locale: const Locale('fr'));
    await tester.scrollUntilVisible(
      find.text('Politique de confidentialité'),
      200,
    );
    expect(find.text('Politique de confidentialité'), findsOneWidget);

    await pumpSettings(tester, locale: const Locale('de'));
    await tester.scrollUntilVisible(find.text('Datenschutzerklärung'), 200);
    expect(find.text('Datenschutzerklärung'), findsOneWidget);
  });
}

class _SignedOutAuthViewModel extends AuthViewModel {
  _SignedOutAuthViewModel(super.ref) : super(restoreOnStart: false) {
    state = const AsyncValue.data(null);
  }
}
