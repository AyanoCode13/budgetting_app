import 'package:budget_planner/data/lock/app_lock_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('stores and verifies PIN; disable clears it', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = AppLockRepository(prefs: prefs);

    expect(await repo.hasPin(), isFalse);
    await repo.setPin('1234');
    await repo.setEnabled(true);
    expect(await repo.hasPin(), isTrue);
    expect(await repo.verifyPin('1234'), isTrue);
    expect(await repo.verifyPin('9999'), isFalse);

    await repo.disable();
    expect(repo.isEnabled(), isFalse);
    expect(await repo.hasPin(), isFalse);
  });
}
