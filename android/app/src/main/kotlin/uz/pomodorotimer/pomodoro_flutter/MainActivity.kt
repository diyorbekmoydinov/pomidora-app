package uz.pomodorotimer.pomodoro_flutter

import android.app.ActivityManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val lockChannel = "uz.pomodorotimer/lock_mode"
    private val dndChannel = "uz.pomodorotimer/dnd"
    private val dndPrefsName = "pomidora_dnd_prefs"
    private val widgetChannelName = "uz.pomodorotimer/home_widget"
    private var widgetChannel: MethodChannel? = null
    private var pendingWidgetAction: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingWidgetAction = intent?.getStringExtra(PomidoraWidgetProvider.EXTRA_WIDGET_ACTION)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, lockChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // "Temir intizom": ilovani ekranga mahkamlash (Screen Pinning / Lock Task)
                    "startLock" -> {
                        runOnUiThread {
                            try {
                                if (!isInLockTask()) startLockTask()
                                result.success(true)
                            } catch (e: Exception) {
                                result.success(false)
                            }
                        }
                    }
                    "stopLock" -> {
                        runOnUiThread {
                            try {
                                stopLockTask()
                            } catch (_: Exception) {}
                            result.success(true)
                        }
                    }
                    "isLocked" -> result.success(isInLockTask())
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, dndChannel)
            .setMethodCallHandler { call, result ->
                val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                when (call.method) {
                    "hasPermission" -> {
                        val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            nm.isNotificationPolicyAccessGranted
                        } else {
                            false
                        }
                        result.success(granted)
                    }
                    "openSettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                                val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    "enableDnd" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                                nm.isNotificationPolicyAccessGranted
                            ) {
                                val prefs = getSharedPreferences(dndPrefsName, Context.MODE_PRIVATE)
                                if (!prefs.getBoolean("dnd_enabled_by_app", false)) {
                                    prefs.edit()
                                        .putInt("saved_dnd_filter", nm.currentInterruptionFilter)
                                        .putBoolean("dnd_enabled_by_app", true)
                                        .apply()
                                }
                                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALARMS)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    "disableDnd" -> {
                        val prefs = getSharedPreferences(dndPrefsName, Context.MODE_PRIVATE)
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                                nm.isNotificationPolicyAccessGranted &&
                                prefs.getBoolean("dnd_enabled_by_app", false)
                            ) {
                                val prevFilter = prefs.getInt(
                                    "saved_dnd_filter",
                                    NotificationManager.INTERRUPTION_FILTER_ALL
                                )
                                nm.setInterruptionFilter(prevFilter)
                                prefs.edit()
                                    .remove("saved_dnd_filter")
                                    .putBoolean("dnd_enabled_by_app", false)
                                    .apply()
                                result.success(true)
                            } else {
                                prefs.edit()
                                    .remove("saved_dnd_filter")
                                    .putBoolean("dnd_enabled_by_app", false)
                                    .apply()
                                result.success(false)
                            }
                        } catch (e: Exception) {
                            prefs.edit()
                                .remove("saved_dnd_filter")
                                .putBoolean("dnd_enabled_by_app", false)
                                .apply()
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        widgetChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannelName)
        widgetChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "updateWidget" -> {
                    try {
                        val prefs = getSharedPreferences(
                            PomidoraWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        prefs.edit().apply {
                            putInt("todayPomodoros", call.argument<Int>("todayPomodoros") ?: 0)
                            putInt("todayMinutes", call.argument<Int>("todayMinutes") ?: 0)
                            putInt("dailyGoal", call.argument<Int>("dailyGoal") ?: 8)
                            putInt("streak", call.argument<Int>("streak") ?: 0)
                            putString("statsDate", call.argument<String>("statsDate") ?: "")
                            putBoolean("isRunning", call.argument<Boolean>("isRunning") ?: false)
                            val endMillis = (call.argument<Number>("endTimeMillis") ?: 0L).toLong()
                            putLong("endTimeMillis", endMillis)
                            putString("readyLabel", call.argument<String>("readyLabel") ?: "Fokusga tayyor")
                            putString("runningLabel", call.argument<String>("runningLabel") ?: "Diqqat davom etmoqda")
                            putString("startLabel", call.argument<String>("startLabel") ?: "▶ Boshlash")
                            putString("minSuffix", call.argument<String>("minSuffix") ?: "min")
                            apply()
                        }
                        PomidoraWidgetProvider.updateAllWidgets(this)
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                "getPendingAction" -> {
                    val act = pendingWidgetAction
                    pendingWidgetAction = null
                    result.success(act)
                }
                "pinWidget" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val appWidgetManager = AppWidgetManager.getInstance(this)
                            val provider = ComponentName(this, PomidoraWidgetProvider::class.java)
                            if (appWidgetManager.isRequestPinAppWidgetSupported) {
                                val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
                                val successIntent = Intent(this, PomidoraWidgetProvider::class.java)
                                val successCallback = PendingIntent.getBroadcast(this, 0, successIntent, flags)
                                val requested = appWidgetManager.requestPinAppWidget(provider, null, successCallback)
                                result.success(requested)
                                return@setMethodCallHandler
                            }
                        }
                        result.success(false)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val action = intent.getStringExtra(PomidoraWidgetProvider.EXTRA_WIDGET_ACTION)
        if (action != null) {
            if (widgetChannel != null) {
                pendingWidgetAction = null
                widgetChannel?.invokeMethod("onWidgetAction", action)
            } else {
                pendingWidgetAction = action
            }
        }
    }

    private fun isInLockTask(): Boolean {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            am.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
        } else {
            @Suppress("DEPRECATION")
            am.isInLockTaskMode
        }
    }
}
