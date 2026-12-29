import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// Syncs "left to spend" to Android / iOS home-screen widgets.
class LeftToSpendWidgetSync {
  static const androidQualifiedName =
      'com.budgeting.budget_planner.LeftToSpendWidgetProvider';

  /// Must match App Group entitlements + WidgetKit UserDefaults suite.
  static const iosAppGroupId = 'group.com.budgeting.budgetPlanner';

  static const iosWidgetKind = 'LeftToSpendWidget';

  static const keyAmount = 'left_to_spend_amount';
  static const keyLabel = 'left_to_spend_label';
  static const keyMonth = 'left_to_spend_month';

  static bool _appGroupReady = false;

  static Future<void> ensureConfigured() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    if (_appGroupReady) return;
    try {
      await HomeWidget.setAppGroupId(iosAppGroupId);
      _appGroupReady = true;
    } catch (_) {
      // Ignore on unsupported hosts / missing entitlements.
    }
  }

  static Future<void> update({
    required String formattedAmount,
    required String label,
    required String monthLabel,
  }) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    try {
      await ensureConfigured();
      await HomeWidget.saveWidgetData<String>(keyAmount, formattedAmount);
      await HomeWidget.saveWidgetData<String>(keyLabel, label);
      await HomeWidget.saveWidgetData<String>(keyMonth, monthLabel);

      if (defaultTargetPlatform == TargetPlatform.android) {
        await HomeWidget.updateWidget(
          qualifiedAndroidName: androidQualifiedName,
        );
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await HomeWidget.updateWidget(
          iOSName: iosWidgetKind,
        );
      }
    } catch (_) {
      // Widget updates must never break the app.
    }
  }
}
