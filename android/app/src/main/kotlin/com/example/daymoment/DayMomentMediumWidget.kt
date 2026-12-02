package com.example.daymoment

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent

class DayMomentMediumWidget : AppWidgetProvider() {
    override fun onUpdate(
        context: Context, manager: AppWidgetManager, ids: IntArray
    ) {
        val upcoming = WidgetBase.loadUpcoming(context)
        for (id in ids) {
            val views = WidgetBase.buildUpcomingViews(context, upcoming)
            views.setOnClickPendingIntent(
                R.id.widget_root, OpenAppPendingIntent.get(context, id)
            )
            manager.updateAppWidget(id, views)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == Intent.ACTION_DATE_CHANGED ||
            intent.action == Intent.ACTION_TIME_CHANGED
        ) {
            val mgr = AppWidgetManager.getInstance(context)
            onUpdate(
                context, mgr,
                mgr.getAppWidgetIds(ComponentName(context, DayMomentMediumWidget::class.java))
            )
        }
    }
}
