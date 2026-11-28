package uz.pomodorotimer.pomodoro_flutter

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class PomidoraWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidgetView(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "pomidora_widget"
        const val ACTION_START_FOCUS = "start_focus"
        const val ACTION_OPEN_APP = "open_app"
        const val EXTRA_WIDGET_ACTION = "widget_action"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val componentName = ComponentName(context, PomidoraWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(componentName)
            for (id in ids) {
                updateWidgetView(context, manager, id)
            }
        }

        private fun updateWidgetView(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val todayStr = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
            val statsDate = prefs.getString("statsDate", "") ?: ""
            val isSameDay = statsDate.isEmpty() || statsDate == todayStr
            val todayPomodoros = if (isSameDay) prefs.getInt("todayPomodoros", 0) else 0
            val todayMinutes = if (isSameDay) prefs.getInt("todayMinutes", 0) else 0
            val dailyGoal = prefs.getInt("dailyGoal", 8).coerceAtLeast(1)
            val streak = prefs.getInt("streak", 0)
            val isRunning = prefs.getBoolean("isRunning", false)
            val endTimeMillis = prefs.getLong("endTimeMillis", 0L)
            val readyLabel = prefs.getString("readyLabel", "Fokusga tayyor") ?: "Fokusga tayyor"
            val runningLabel = prefs.getString("runningLabel", "Diqqat davom etmoqda") ?: "Diqqat davom etmoqda"
            val startLabel = prefs.getString("startLabel", "▶ Boshlash") ?: "▶ Boshlash"
            val minSuffix = prefs.getString("minSuffix", "min") ?: "min"

            val views = RemoteViews(context.packageName, R.layout.pomidora_widget)
            views.setTextViewText(R.id.widget_streak, "🔥 $streak")
            views.setTextViewText(
                R.id.widget_stats,
                "$todayPomodoros / $dailyGoal 🍅 · $todayMinutes $minSuffix"
            )
            val progressPct = ((todayPomodoros * 100) / dailyGoal).coerceIn(0, 100)
            views.setProgressBar(R.id.widget_progress, 100, progressPct, false)
            views.setTextViewText(R.id.widget_action_btn, startLabel)

            val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0

            val refreshIntent = Intent(context, PomidoraWidgetProvider::class.java).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(appWidgetId))
            }
            val refreshPending = PendingIntent.getBroadcast(
                context,
                200 + appWidgetId,
                refreshIntent,
                flags
            )
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager

            val now = System.currentTimeMillis()
            val remainingMillis = endTimeMillis - now
            if (isRunning && remainingMillis > 0) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    val base = SystemClock.elapsedRealtime() + remainingMillis
                    views.setViewVisibility(R.id.widget_status, View.GONE)
                    views.setViewVisibility(R.id.widget_chronometer, View.VISIBLE)
                    views.setChronometerCountDown(R.id.widget_chronometer, true)
                    views.setChronometer(R.id.widget_chronometer, base, "%s", true)
                } else {
                    val mins = (remainingMillis / 60000L).toInt().coerceAtLeast(1)
                    views.setViewVisibility(R.id.widget_chronometer, View.GONE)
                    views.setViewVisibility(R.id.widget_status, View.VISIBLE)
                    views.setTextViewText(R.id.widget_status, "$runningLabel ($mins $minSuffix)")
                }
                views.setViewVisibility(R.id.widget_action_btn, View.GONE)
                alarmManager?.set(AlarmManager.RTC, endTimeMillis + 1000L, refreshPending)
            } else {
                alarmManager?.cancel(refreshPending)
                views.setViewVisibility(R.id.widget_chronometer, View.GONE)
                views.setViewVisibility(R.id.widget_status, View.VISIBLE)
                views.setTextViewText(R.id.widget_status, readyLabel)
                views.setViewVisibility(R.id.widget_action_btn, View.VISIBLE)
            }

            val openIntent = Intent(context, MainActivity::class.java).apply {
                action = "uz.pomodorotimer.OPEN_FROM_WIDGET"
                putExtra(EXTRA_WIDGET_ACTION, ACTION_OPEN_APP)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            }
            val openPending = PendingIntent.getActivity(context, 101, openIntent, flags)
            views.setOnClickPendingIntent(R.id.widget_root, openPending)

            val startIntent = Intent(context, MainActivity::class.java).apply {
                action = "uz.pomodorotimer.START_FROM_WIDGET"
                putExtra(EXTRA_WIDGET_ACTION, ACTION_START_FOCUS)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            }
            val startPending = PendingIntent.getActivity(context, 102, startIntent, flags)
            views.setOnClickPendingIntent(R.id.widget_action_btn, startPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
