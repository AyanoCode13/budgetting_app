import 'package:budget_planner/widgets/category_visual.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Bills uses a receipt icon from the name or stored key', () {
    final fromName = categoryVisualFor('Bills');
    expect(fromName.icon, Icons.receipt_long_outlined);

    final fromKey = categoryVisualFor('Anything', iconKey: 'bills');
    expect(fromKey.icon, Icons.receipt_long_outlined);
    expect(categoryIconCatalog.any((option) => option.key == 'bills'), isTrue);
  });
}
