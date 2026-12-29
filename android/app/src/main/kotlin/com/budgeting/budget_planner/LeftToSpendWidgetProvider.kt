package com.budgeting.budget_planner

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class LeftToSpendWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.left_to_spend_widget).apply {
                val label = widgetData.getString("left_to_spend_label", null)
                    ?: context.getString(R.string.left_to_spend_widget_default_label)
                val amount = widgetData.getString("left_to_spend_amount", null) ?: "—"
                val month = widgetData.getString("left_to_spend_month", null) ?: ""

                setTextViewText(R.id.widget_label, label)
                setTextViewText(R.id.widget_amount, amount)
                setTextViewText(R.id.widget_month, month)

                val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
