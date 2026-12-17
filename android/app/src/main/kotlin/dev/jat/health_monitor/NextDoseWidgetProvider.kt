package dev.jat.health_monitor

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.widget.RemoteViews

/// Home-screen widget showing the next medicine dose.
/// Matches the app's redesign: glass card, sage chip, leaf badge —
/// with a dark (obsidian + glowing teal) variant that follows the
/// system theme at update time.
/// Text content is pushed from Dart via MainActivity's MethodChannel.
class NextDoseWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = baseViews(context)
        for (id in ids) manager.updateAppWidget(id, views)
    }

    companion object {
        private fun isDark(context: Context): Boolean =
            (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
                Configuration.UI_MODE_NIGHT_YES

        private fun baseViews(context: Context): RemoteViews {
            val dark = isDark(context)
            val views = RemoteViews(context.packageName, R.layout.next_dose_widget)
            views.setInt(R.id.widget_root, "setBackgroundResource",
                if (dark) R.drawable.widget_bg_dark else R.drawable.widget_bg)
            views.setInt(R.id.widget_badge, "setBackgroundResource",
                if (dark) R.drawable.widget_badge_bg_dark else R.drawable.widget_badge_bg)
            views.setInt(R.id.widget_leaf, "setImageResource",
                if (dark) R.drawable.widget_leaf_dark else R.drawable.widget_leaf)
            views.setInt(R.id.widget_chip, "setBackgroundResource",
                if (dark) R.drawable.widget_chip_bg_dark else R.drawable.widget_chip_bg)
            // Chip text + headline + body + time colors per theme.
            val chipColor = if (dark) 0xFF7CEFD9.toInt() else 0xFF335C41.toInt()
            val textColor = if (dark) 0xFFF5F3EC.toInt() else 0xFF1C2320.toInt()
            val dimColor = if (dark) 0xFFC7CFC6.toInt() else 0xFF49544D.toInt()
            views.setTextColor(R.id.widget_chip, chipColor)
            views.setTextColor(R.id.widget_headline, textColor)
            views.setTextColor(R.id.widget_body, dimColor)
            views.setTextColor(R.id.widget_time, dimColor)

            views.setTextViewText(R.id.widget_chip, "NEXT DOSE")
            views.setTextViewText(R.id.widget_time, "")
            views.setTextViewText(
                R.id.widget_headline,
                context.getString(context.applicationInfo.labelRes)
            )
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

        fun updateAll(
            context: Context,
            chip: String,
            headline: String,
            sub: String,
            time: String,
            showChip: Boolean,
        ) {
            val manager = AppWidgetManager.getInstance(context)
            val widget = android.content.ComponentName(context, NextDoseWidgetProvider::class.java)
            val views = baseViews(context)
            views.setTextViewText(R.id.widget_chip, chip)
            views.setViewVisibility(
                R.id.widget_chip,
                if (showChip) android.view.View.VISIBLE else android.view.View.INVISIBLE
            )
            views.setTextViewText(R.id.widget_headline, headline)
            views.setTextViewText(R.id.widget_body, sub)
            views.setTextViewText(R.id.widget_time, time)
            for (id in manager.getAppWidgetIds(widget)) {
                manager.updateAppWidget(id, views)
            }
        }
    }
}
