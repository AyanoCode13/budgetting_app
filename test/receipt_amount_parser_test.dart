import 'package:budget_planner/domain/receipt_amount_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('prefers labeled total line', () {
    const text = '''
Coffee
2.50
Tax 0.40
TOTAL 12.90
''';
    expect(parseReceiptAmount(text), 12.90);
  });

  test('falls back to largest amount', () {
    const text = '''
Item A 3.00
Item B 9.50
''';
    expect(parseReceiptAmount(text), 9.50);
  });

  test('parses European decimal comma', () {
    const text = 'Total 19,99';
    expect(parseReceiptAmount(text), 19.99);
  });

  test('returns null when no amounts', () {
    expect(parseReceiptAmount('thank you'), isNull);
  });
}
