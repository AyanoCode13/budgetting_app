import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/view_model/home_view_model.dart';
import 'spend_form_view.dart';

/// Opens the spend log sheet, optionally prefilled from a planned expense.
Future<void> showLogSpendSheet(
  BuildContext context,
  WidgetRef ref, {
  Expense? linkedExpense,
}) async {
  final l10n = AppLocalizations.of(context);
  final categories = ref.read(categoriesModelProvider).asData?.value;
  final expenses = ref.read(expensesModelProvider).asData?.value ?? const [];

  if (categories == null || categories.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.createCategoriesFirst)),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SpendFormView(
      categories: categories,
      expenses: expenses,
      prefillExpense: linkedExpense,
    ),
  );
}
