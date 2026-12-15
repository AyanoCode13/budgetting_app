import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// Syncs "left to spend" to the OS home-screen widget (Android today).
class LeftToSpendWidgetSync {
  static const androidQualifiedName =
      'com.budgeting.budgeting_app.LeftToSpendWidgetProvider';

  static const keyAmount = 'left_to_spend_amount';
  static const keyLabel = 'left_to_spend_label';
  static const keyMonth = 'left_to_spend_month';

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
      await HomeWidget.saveWidgetData<String>(keyAmount, formattedAmount);
      await HomeWidget.saveWidgetData<String>(keyLabel, label);
      await HomeWidget.saveWidgetData<String>(keyMonth, monthLabel);

      if (defaultTargetPlatform == TargetPlatform.android) {
        await HomeWidget.updateWidget(
          qualifiedAndroidName: androidQualifiedName,
        );
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await HomeWidget.updateWidget(
          iOSName: 'LeftToSpendWidget',
        );
      }
    } catch (_) {
      // Widget updates must never break the app.
    }
  }
}
