import 'package:lunar/lunar.dart';

const List<String> _weekdays = ['一', '二', '三', '四', '五', '六', '日'];

/// 公历 → 农历文本，例如「农历冬月初四」
String toLunarText(DateTime date) {
  final lunar = Solar.fromDate(date).getLunar();
  return '农历${lunar.getMonthInChinese()}月${lunar.getDayInChinese()}';
}

/// 公历 → 农历短文本（不带「农历」前缀），例如「冬月初四」
String lunarShortText(DateTime date) {
  final lunar = Solar.fromDate(date).getLunar();
  return '${lunar.getMonthInChinese()}月${lunar.getDayInChinese()}';
}

/// 日历格副标题：节气 / 农历节日优先，否则显示农历日
String lunarDayLabel(DateTime date) {
  final lunar = Solar.fromDate(date).getLunar();
  final jieQi = lunar.getJieQi();
  if (jieQi.isNotEmpty) return jieQi;
  final festivals = lunar.getFestivals();
  if (festivals.isNotEmpty) return festivals.first;
  return lunar.getDayInChinese();
}

/// 中文月名，例如「冬月」「腊月」
String lunarMonthName(DateTime date) =>
    '${Solar.fromDate(date).getLunar().getMonthInChinese()}月';

/// 全中文公历文本，例如「2026年12月12日 星期六」
String solarFullText(DateTime date) =>
    '${date.year}年${date.month}月${date.day}日 星期${_weekdays[date.weekday - 1]}';

/// 日期区双历展示：公历 + 农历
String dualDateText(DateTime date) => '公历 ${solarFullText(date)} · ${toLunarText(date)}';

/// 农历（年/月/日）→ 公历；month 为负数表示闰月
DateTime lunarToSolar(int year, int month, int day) {
  final solar = Lunar.fromYmd(year, month, day).getSolar();
  return DateTime(solar.getYear(), solar.getMonth(), solar.getDay());
}

/// 农历某月的天数；month 为负数表示闰月
int lunarMonthDays(int year, int month) =>
    LunarMonth.fromYm(year, month)?.getDayCount() ?? 30;

/// 农历月标题，例如「丙午年 冬月」
String lunarMonthTitle(int year, int month) {
  final sample = Lunar.fromYmd(year, month, 1);
  return '${sample.getYearInChinese()}年 ${sample.getMonthInChinese()}月';
}

/// 卡片副标题：开启农历时显示「公历 · 农历」
String eventSubtitle(DateTime date, bool showLunar) =>
    showLunar ? '${solarFullText(date)} · ${toLunarText(date)}' : solarFullText(date);
