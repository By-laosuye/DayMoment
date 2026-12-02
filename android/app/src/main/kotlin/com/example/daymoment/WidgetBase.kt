package com.example.daymoment

import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/// 1×1：开关选中的那一个
data class WidgetOne(
    val title: String,
    val type: String,
    val date: String,
    val days: Int
)

/// 4×2「即将到来」的一条：倒计时目标日 或 自定义提醒节点
data class UpcomingEvent(
    val title: String,
    val label: String,
    val kind: String, // ms = 提醒节点，cd = 倒计时
    val date: String,
    val days: Int
)

object WidgetBase {
    private const val PREFS = "widget_prefs"
    private const val KEY_ONE = "widget_one"
    private const val KEY_UPCOMING = "widget_upcoming"

    fun loadOne(context: Context): WidgetOne? {
        val sp: SharedPreferences =
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val raw = sp.getString(KEY_ONE, "") ?: ""
        if (raw.isEmpty() || raw == "{}") return null
        return try {
            val o = JSONObject(raw)
            WidgetOne(
                title = o.optString("title"),
                type = o.optString("type", "countUp"),
                date = o.optString("date"),
                days = o.optInt("days")
            )
        } catch (_: Exception) {
            null
        }
    }

    fun loadUpcoming(context: Context): List<UpcomingEvent> {
        val sp: SharedPreferences =
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val raw = sp.getString(KEY_UPCOMING, "[]") ?: "[]"
        val result = mutableListOf<UpcomingEvent>()
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                result.add(
                    UpcomingEvent(
                        title = o.optString("title"),
                        label = o.optString("label"),
                        kind = o.optString("kind", "cd"),
                        date = o.optString("date"),
                        days = o.optInt("days")
                    )
                )
            }
        } catch (_: Exception) { }
        return result
    }

    /// 跨零点后按目标日重算：倒计时=剩余天数，正向累计=第 N 天
    private fun recalcDays(date: String, type: String, fallback: Int): Int {
        return try {
            val sdf = SimpleDateFormat("yyyy-MM-dd", Locale.CHINA)
            val target = Calendar.getInstance().apply {
                time = sdf.parse(date) ?: return fallback
                zeroTime()
            }
            val today = Calendar.getInstance().apply { zeroTime() }
            val diff = ((today.timeInMillis - target.timeInMillis) / 86400000L).toInt()
            if (type == "countUp") diff + 1 else -diff
        } catch (_: Exception) {
            fallback
        }
    }

    /// 距离目标日还有几天（倒计时/提醒节点都用这个）
    private fun daysUntil(date: String, fallback: Int): Int {
        return try {
            val sdf = SimpleDateFormat("yyyy-MM-dd", Locale.CHINA)
            val target = Calendar.getInstance().apply {
                time = sdf.parse(date) ?: return fallback
                zeroTime()
            }
            val today = Calendar.getInstance().apply { zeroTime() }
            ((target.timeInMillis - today.timeInMillis) / 86400000L).toInt()
        } catch (_: Exception) {
            fallback
        }
    }

    private fun Calendar.zeroTime() {
        set(Calendar.HOUR_OF_DAY, 0)
        set(Calendar.MINUTE, 0)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
    }

    /// 从 yyyy-MM-dd 取 MM-dd 显示
    private fun shortDate(date: String): String {
        val parts = date.split("-")
        return if (parts.size == 3) "${parts[1]}-${parts[2]}" else date
    }

    // ==================== 1×1 ====================
    fun buildOneViews(context: Context, one: WidgetOne?): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_1x1)
        val hasData = one != null
        views.setViewVisibility(R.id.widget_cap, if (hasData) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_number, if (hasData) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_unit, if (hasData) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_date, if (hasData) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_empty, if (hasData) View.GONE else View.VISIBLE)
        if (one != null) {
            views.setTextViewText(R.id.widget_cap, one.title)
            val n = recalcDays(one.date, one.type, one.days)
            views.setTextViewText(R.id.widget_number, n.toString())
            views.setTextViewText(R.id.widget_date, shortDate(one.date))
        }
        return views
    }

    // ==================== 4×2 即将到来 ====================
    fun buildUpcomingViews(context: Context, list: List<UpcomingEvent>): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_4x2)
        val rows = list.take(3)
        val hasData = rows.isNotEmpty()

        views.setTextViewText(R.id.widget_count, "${rows.size} 个")
        views.setViewVisibility(R.id.widget_list, if (hasData) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_empty, if (hasData) View.GONE else View.VISIBLE)

        val rowIds = intArrayOf(R.id.widget_row1, R.id.widget_row2, R.id.widget_row3)
        val divIds = intArrayOf(R.id.widget_div1, R.id.widget_div2)
        val rankIds = intArrayOf(R.id.rank1, R.id.rank2, R.id.rank3)
        val nameIds = intArrayOf(R.id.name1, R.id.name2, R.id.name3)
        val badgeMsIds = intArrayOf(R.id.badge_ms1, R.id.badge_ms2, R.id.badge_ms3)
        val badgeCdIds = intArrayOf(R.id.badge_cd1, R.id.badge_cd2, R.id.badge_cd3)
        val dateIds = intArrayOf(R.id.date1, R.id.date2, R.id.date3)
        val numIds = intArrayOf(R.id.num1, R.id.num2, R.id.num3)

        for (i in 0..2) {
            val visible = i < rows.size
            views.setViewVisibility(rowIds[i], if (visible) View.VISIBLE else View.GONE)
            if (i < 2) {
                views.setViewVisibility(divIds[i], if (i + 1 < rows.size) View.VISIBLE else View.GONE)
            }
            if (visible) {
                val e = rows[i]
                views.setTextViewText(rankIds[i], (i + 1).toString())
                views.setTextViewText(nameIds[i], e.title)
                views.setTextViewText(badgeMsIds[i], e.label)
                views.setTextViewText(badgeCdIds[i], e.label)
                views.setViewVisibility(badgeMsIds[i], if (e.kind == "ms") View.VISIBLE else View.GONE)
                views.setViewVisibility(badgeCdIds[i], if (e.kind != "ms") View.VISIBLE else View.GONE)
                views.setTextViewText(dateIds[i], shortDate(e.date))
                val num = if (e.kind == "up")
                    recalcDays(e.date, "countUp", e.days)
                else
                    daysUntil(e.date, e.days)
                views.setTextViewText(numIds[i], num.toString())
            }
        }
        return views
    }
}
