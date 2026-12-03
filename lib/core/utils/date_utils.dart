import 'dart:math';
import 'package:intl/intl.dart';
import 'package:lunar/lunar.dart';
import 'package:daymoment/core/constants.dart';
import 'package:daymoment/data/models/day_event.dart';
import 'lunar_utils.dart';

/// 按自然日计算相差天数（同一天返回 0）
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day);
  final b = DateTime(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// 农历某年某月某日对应的公历日期。
/// 闰月年份不存在该闰月时自动回退到同名普通月；日期超出当月天数时取月末。
DateTime lunarOccurrence(int lunarMonth, int lunarDay, int year) {
  var month = lunarMonth;
  if (month < 0) {
    final leap = LunarYear.fromYear(year).getLeapMonth();
    if (leap != -month) month = -month;
  }
  final day = min(lunarDay, LunarMonth.fromYm(year, month)?.getDayCount() ?? 30);
  final solar = Lunar.fromYmd(year, month, day).getSolar();
  return DateTime(solar.getYear(), solar.getMonth(), solar.getDay());
}

/// 计算卡片显示天数
/// - 正向累计：当天算第 1 天
/// - 倒计时：当天为 0（显示「就是今天」），剩余为 N
/// - 阳历按年重复：按公历月日滚动
/// - 农历按年重复：按农历月日重新换算当年公历日期
int displayDays(DayEvent event, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  var target = event.targetDate;

  if (event.repeat == RepeatMode.yearly) {
    if (event.isLunar) {
      final lunar = Solar.fromDate(event.targetDate).getLunar();
      target = lunarOccurrence(lunar.getMonth(), lunar.getDay(), n.year);
      if (event.type == EventType.countdown && target.isBefore(today)) {
        target = lunarOccurrence(lunar.getMonth(), lunar.getDay(), n.year + 1);
      }
    } else {
      final month = event.targetDate.month;
      final day = min(event.targetDate.day, _daysInMonth(n.year, month));
      target = DateTime(n.year, month, day);
      if (event.type == EventType.countdown && target.isBefore(today)) {
        target = DateTime(
          n.year + 1,
          month,
          min(event.targetDate.day, _daysInMonth(n.year + 1, month)),
        );
      }
    }
  }

  return event.type == EventType.countUp
      ? daysBetween(target, n) + 1
      : daysBetween(n, target);
}

String formatDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
String formatDateCn(DateTime d) => '${formatDate(d)} 星期${weekdayCn(d.weekday)}';
String weekdayCn(int w) => ['一', '二', '三', '四', '五', '六', '日'][w - 1];

/// 排序：置顶优先 → 正向按开始日倒序 / 倒计时按目标日正序
List<DayEvent> sortEvents(List<DayEvent> list, {DateTime? now}) {
  final copy = [...list];
  copy.sort((a, b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    if (a.type != b.type) return a.type == EventType.countUp ? -1 : 1;
    return a.type == EventType.countdown
        ? a.targetDate.compareTo(b.targetDate)
        : b.targetDate.compareTo(a.targetDate);
  });
  return copy;
}

String dayLabel(DayEvent e, {DateTime? now}) {
  final d = displayDays(e, now: now);
  if (e.type == EventType.countdown && d == 0) return '就是今天';
  return d.toString();
}

/// 日期展示文本（详情页等宽处使用）：
/// 开启「农历显示」时显示「公历 · 农历」双历，关闭时只显示公历。
/// 这样无论事件本身是阳历还是农历，开关切换都有明显视觉变化。
String eventDateText(DayEvent e, {bool showLunar = true}) {
  final d = e.targetDate;
  final solar = '${d.year}年${d.month}月${d.day}日 星期${weekdayCn(d.weekday)}';
  if (!showLunar) return solar;
  final lunar = Solar.fromDate(d).getLunar();
  return '$solar · 农历${lunar.getMonthInChinese()}月${lunar.getDayInChinese()}';
}

/// 卡片紧凑版日期：按事件自身历法展示完整日期，不再同时显示双历。
/// 农历事件显示农历年月日，阳历事件显示公历年月日与星期。
String eventDateTextCompact(DayEvent e, {bool showLunar = true}) {
  final d = e.targetDate;
  if (e.isLunar) {
    final lunar = Solar.fromDate(d).getLunar();
    return '农历${lunar.getYear()}年${lunar.getMonthInChinese()}月${lunar.getDayInChinese()}';
  }
  return '${d.year}年${d.month}月${d.day}日 星期${weekdayCn(d.weekday)}';
}

/// 制定日期时的展示文本（编辑页、列表页共用）
String eventDateShortText(DayEvent e) {
  final d = e.targetDate;
  return e.isLunar ? toLunarText(d) : '${d.year}年${d.month}月${d.day}日';
}
