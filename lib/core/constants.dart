enum EventType { countUp, countdown }
enum RepeatMode { yearly, monthly, once, none }

/// 自定义提醒类型
enum ReminderKind { byDays, byDate }

/// 按天数提醒的数值单位：天 / 月 / 年
enum ReminderUnit { day, month, year }

const String appVersion = '1.0.1';
const int appBuild = 2;

const String presetClassic = 'classic';   // 经典日历
const String presetNote = 'note';         // 便签回忆
const String presetNight = 'night';       // 夜色模式

const Map<String, String> kTemplateNames = {
  presetClassic: '经典日历',
  presetNote: '便签回忆',
  presetNight: '夜色模式',
};
