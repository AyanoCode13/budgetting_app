import 'dart:convert';

import '../models/category.dart';
import '../models/expense.dart';
import '../models/income_category.dart';
import '../models/income_source.dart';
import '../models/saving_contribution.dart';
import '../models/saving_goal.dart';
import '../models/spend_transaction.dart';

const backupFormatId = 'budgeting_app_backup';
const backupFormatVersion = 1;

class BackupSettingsSnapshot {
  const BackupSettingsSnapshot({
    this.languageCode,
    required this.currencyCode,
    required this.themeMode,
    required this.budgetRolloverUsesActuals,
  });

  final String? languageCode;
  final String currencyCode;
  final String themeMode;
  final bool budgetRolloverUsesActuals;

  factory BackupSettingsSnapshot.fromJson(Map<String, dynamic> json) {
    return BackupSettingsSnapshot(
      languageCode: json['languageCode'] as String?,
      currencyCode: json['currencyCode'] as String? ?? 'EUR',
      themeMode: json['themeMode'] as String? ?? 'system',
      budgetRolloverUsesActuals:
          json['budgetRolloverUsesActuals'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'languageCode': languageCode,
        'currencyCode': currencyCode,
        'themeMode': themeMode,
        'budgetRolloverUsesActuals': budgetRolloverUsesActuals,
      };
}

class BackupBundle {
  const BackupBundle({
    required this.exportedAt,
    required this.settings,
    required this.incomeCategories,
    required this.categories,
    required this.incomes,
    required this.expenses,
    required this.spendTransactions,
    required this.savingGoals,
    required this.savingContributions,
    this.version = backupFormatVersion,
  });

  final int version;
  final DateTime exportedAt;
  final BackupSettingsSnapshot settings;
  final List<IncomeCategory> incomeCategories;
  final List<BudgetCategory> categories;
  final List<IncomeSource> incomes;
  final List<Expense> expenses;
  final List<SpendTransaction> spendTransactions;
  final List<SavingGoal> savingGoals;
  final List<SavingContribution> savingContributions;

  Map<String, dynamic> toJson() => {
        'format': backupFormatId,
        'version': version,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'settings': settings.toJson(),
        'incomeCategories':
            incomeCategories.map((e) => e.toCacheJson()).toList(),
        'categories': categories.map((e) => e.toCacheJson()).toList(),
        'incomes': incomes.map((e) => e.toCacheJson()).toList(),
        'expenses': expenses.map((e) => e.toCacheJson()).toList(),
        'spendTransactions':
            spendTransactions.map((e) => e.toCacheJson()).toList(),
        'savingGoals': savingGoals.map((e) => e.toCacheJson()).toList(),
        'savingContributions':
            savingContributions.map((e) => e.toCacheJson()).toList(),
      };

  String encodePretty() => const JsonEncoder.withIndent('  ').convert(toJson());

  static BackupBundle decode(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const BackupFormatException('Backup root must be a JSON object.');
    }
    return BackupBundle.fromJson(Map<String, dynamic>.from(decoded));
  }

  factory BackupBundle.fromJson(Map<String, dynamic> json) {
    final format = json['format'] as String?;
    final version = json['version'];
    if (format != backupFormatId) {
      throw const BackupFormatException('Unrecognized backup format.');
    }
    if (version is! int || version != backupFormatVersion) {
      throw BackupFormatException(
        'Unsupported backup version: $version (expected $backupFormatVersion).',
      );
    }

    final settingsRaw = json['settings'];
    if (settingsRaw is! Map) {
      throw const BackupFormatException('Missing settings object.');
    }

    return BackupBundle(
      version: version,
      exportedAt: DateTime.parse(json['exportedAt'] as String),
      settings: BackupSettingsSnapshot.fromJson(
        Map<String, dynamic>.from(settingsRaw),
      ),
      incomeCategories: _mapList(json['incomeCategories'], IncomeCategory.fromJson),
      categories: _mapList(json['categories'], BudgetCategory.fromJson),
      incomes: _mapList(json['incomes'], IncomeSource.fromJson),
      expenses: _mapList(json['expenses'], Expense.fromJson),
      spendTransactions:
          _mapList(json['spendTransactions'], SpendTransaction.fromJson),
      savingGoals: _mapList(json['savingGoals'], SavingGoal.fromJson),
      savingContributions:
          _mapList(json['savingContributions'], SavingContribution.fromJson),
    );
  }
}

/// Parents before children so FK restores succeed.
List<BudgetCategory> categoriesParentsFirst(List<BudgetCategory> categories) {
  final tops = categories.where((c) => c.parentId == null).toList();
  final children = categories.where((c) => c.parentId != null).toList();
  return [...tops, ...children];
}

List<T> _mapList<T>(
  Object? raw,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (raw == null) return const [];
  if (raw is! List) {
    throw const BackupFormatException('Expected a JSON array.');
  }
  return raw
      .whereType<Map>()
      .map((e) => fromJson(Map<String, dynamic>.from(e)))
      .toList();
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}
