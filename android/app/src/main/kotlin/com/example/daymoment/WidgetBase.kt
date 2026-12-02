package com.example.daymoment

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

data class WidgetEvent(
    val id: Int,
    val title: String,
    val type: String,
    val date: String,
    val days: Int,
    val pinned: Boolean
)

object WidgetBase {

    private const val PREFS = "widget_prefs"
    private const val KEY = "events"

    fun loadEvents(context: Context): List<WidgetEvent> {
        val sp: SharedPreferences =
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val raw = sp.getString(KEY, "[]") ?: "[]"
        val result = mutableListOf<WidgetEvent>()
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                result.add(
                    WidgetEvent(
                        id = o.optInt("id"),
                        title = o.optString("title"),
                        type = o.optString("type", "countUp"),
                        date = o.optString("date"),
                        days = o.optInt("days"),
                        pinned = o.optBoolean("pinned")
                    )
                )
            }
        } catch (_: Exception) { }
        return result.sortedWith(
            compareByDescending<WidgetEvent> { it.pinned }
                .thenBy { if (it.type == "countdown") it.days else Int.MAX_VALUE - it.days }
        )
    }

    /// 跨零点后按 date 重算天数（countUp: 第 N 天；countdown: 剩余 N 天）
    fun recalcDays(e: WidgetEvent): Int {
        return try {
            val sdf = SimpleDateFormat("yyyy-MM-dd", Locale.CHINA)
            val target = Calendar.getInstance().apply {
                time = sdf.parse(e.date) ?: return e.days
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val today = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val diff = ((today.timeInMillis - target.timeInMillis) / 86400000L).toInt()
            if (e.type == "countUp") diff + 1 else -diff
        } catch (_: Exception) { e.days }
    }

    fun buildViews(context: Context, layout: Int, events: List<WidgetEvent>): RemoteViews {
        val views = RemoteViews(context.packageName, layout)
        val first = events.firstOrNull()
        val days = first?.let { recalcDays(it) } ?: 0
        val title = first?.title ?: "记录新日子"

        views.setTextViewText(R.id.widget_title, title)
        views.setTextViewText(R.id.widget_number, days.toString())

        if (layout == R.layout.widget_2x1) {
            views.setTextViewText(R.id.widget_date, first?.date ?: "点击添加")
        } else {
            // 4×2 专属字段
            views.setTextViewText(R.id.widget_name, title)
            views.setTextViewText(
                R.id.widget_start,
                if (first != null) "起始日：${first.date}" else "还没有记录的日子"
            )
            views.setViewVisibility(
                R.id.widget_content,
                if (first != null) View.VISIBLE else View.GONE
            )
        }
        // 无数据时显示占位，避免空白
        views.setViewVisibility(
            R.id.widget_empty,
            if (first == null) View.VISIBLE else View.GONE
        )
        return views
    }
}
