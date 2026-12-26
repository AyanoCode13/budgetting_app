import 'package:budgeting_app/domain/models/bank_transaction.dart';
import 'package:budgeting_app/domain/models/premium_entitlement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('active premium without expiry is entitled', () {
    const entitlement = PremiumEntitlement(status: 'active');
    expect(entitlement.isPremium, isTrue);
  });

  test('expired premium is not entitled', () {
    final entitlement = PremiumEntitlement(
      status: 'active',
      premiumUntil: DateTime.utc(2020, 1, 1),
    );
    expect(entitlement.isPremium, isFalse);
  });

  test('free status is not entitled', () {
    expect(PremiumEntitlement.free.isPremium, isFalse);
  });

  test('debit inbox rows are spend candidates', () {
    final tx = BankInboxTransaction.fromJson({
      'id': 'tx-1',
      'amount': -42.5,
      'currency': 'RON',
      'booked_on': '2026-12-01',
      'merchant': 'Mega Image',
      'category_id': 'cat-1',
      'review_status': 'pending',
    });
    expect(tx.isDebit, isTrue);
    expect(tx.displayAmount, 42.5);
    expect(tx.merchant, 'Mega Image');
    expect(tx.categoryId, 'cat-1');
  });

  test('credit inbox rows stay out of spend confirm', () {
    final tx = BankInboxTransaction.fromJson({
      'id': 'tx-2',
      'amount': 1200,
      'currency': 'RON',
      'booked_on': '2026-12-02',
      'description': 'Salary',
      'review_status': 'pending',
    });
    expect(tx.isCredit, isTrue);
    expect(tx.isDebit, isFalse);
    expect(tx.merchant, 'Salary');
  });
}
