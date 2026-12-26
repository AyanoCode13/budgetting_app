import 'package:budgeting_app/data/premium/bank_repository.dart';
import 'package:budgeting_app/domain/models/bank_account.dart';
import 'package:budgeting_app/domain/models/bank_connection.dart';
import 'package:budgeting_app/domain/models/bank_transaction.dart';
import 'package:budgeting_app/domain/models/premium_entitlement.dart';
import 'package:budgeting_app/features/premium/view/premium_messages.dart';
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

  test('connection and account selects omit token columns', () {
    expect(bankConnectionSelectColumns.contains('access_token'), isFalse);
    expect(bankConnectionSelectColumns.contains('refresh_token'), isFalse);
    expect(bankAccountSelectColumns.contains('access_token'), isFalse);
    expect(bankConnectionSelectColumns.contains('*'), isFalse);
    expect(bankAccountSelectColumns.contains('*'), isFalse);
  });

  test('account json maps iban_last4 from granted columns', () {
    final account = LinkedBankAccount.fromJson({
      'id': 'acc-1',
      'name': 'Current',
      'connection_id': 'conn-1',
      'iban_last4': '1234',
      'currency': 'RON',
    });
    expect(account.iban, '1234');
    expect(account.connectionId, 'conn-1');
  });

  test('connection json maps provider_requisition_id', () {
    final connection = BankConnection.fromJson({
      'id': 'conn-1',
      'institution_name': 'Banca Transilvania',
      'status': 'linked',
      'provider_requisition_id': 'req-9',
    });
    expect(connection.requisitionId, 'req-9');
  });

  test('function_not_configured errors map to a stable code', () {
    expect(
      premiumErrorCode(StateError('function_not_configured')),
      'function_not_configured',
    );
  });
}
