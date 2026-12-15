package dev.jat.health_monitor

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/// Home-screen widget showing the next medicine dose.
/// Text content is pushed from Dart via MainActivity's MethodChannel.
class NextDoseWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = baseViews(context)
        for (id in ids) manager.updateAppWidget(id, views)
    }

    companion object {
        fun baseViews(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.next_dose_widget)
            views.setTextViewText(R.id.widget_title, "My Health")
            views.setTextViewText(
                R.id.widget_body,
                "Open the app to see your next dose."
            )
            val intent = Intent(context, MainActivity::class.java)
            val pending = PendingIntent.getActivity(
                context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            return views
        }

        fun updateAll(context: Context, title: String, body: String) {
            val manager = AppWidgetManager.getInstance(context)
            val widget = android.content.ComponentName(context, NextDoseWidgetProvider::class.java)
            val views = baseViews(context)
            views.setTextViewText(R.id.widget_title, title)
            views.setTextViewText(R.id.widget_body, body)
            for (id in manager.getAppWidgetIds(widget)) {
                manager.updateAppWidget(id, views)
            }
        }
    }
}
