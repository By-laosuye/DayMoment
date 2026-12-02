package com.example.daymoment

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.daymoment/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "updateWidgetData" -> {
                    val one = call.argument<String>("one") ?: "{}"
                    val upcoming = call.argument<String>("upcoming") ?: "[]"
                    getSharedPreferences("widget_prefs", MODE_PRIVATE)
                        .edit()
                        .putString("widget_one", one)
                        .putString("widget_upcoming", upcoming)
                        .apply()

                    val mgr = AppWidgetManager.getInstance(this)
                    listOf(DayMomentSmallWidget::class.java, DayMomentMediumWidget::class.java)
                        .forEach { clazz ->
                            val ids = mgr.getAppWidgetIds(ComponentName(this, clazz))
                            val intent = Intent(this, clazz).apply {
                                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                            }
                            sendBroadcast(intent)
                        }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
