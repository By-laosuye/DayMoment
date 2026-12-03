import 'dart:convert';
import 'package:isar/isar.dart';
import 'package:daymoment/core/constants.dart';

part 'day_event.g.dart';

/// 自定义提醒节点：支持「按天/月/年」与「指定日期时间」两种类型，可单独开关。
class Milestone {
  final ReminderKind kind;
  final int days;            // kind=byDays 时的数值（配合 unit 表示天/月/年）
  final ReminderUnit unit;   // kind=byDays 时的单位
  final int advanceDays;     // 提前提醒天数：0=当天一次；>0=目标前N天每天一次（目标当天不提醒）
  final DateTime? atDate;    // kind=byDate 时使用（含年月日）
  final String label;
  final String message;      // 自定义提醒文案（留空用智能默认）
  bool enabled;
  int? hour;
  int? minute;

  Milestone({
    this.kind = ReminderKind.byDays,
    this.days = 0,
    this.unit = ReminderUnit.day,
    this.advanceDays = 0,
    this.atDate,
    this.label = '',
    this.message = '',
    this.enabled = true,
    this.hour,
    this.minute,
  });

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'days': days,
        'unit': unit.name,
        'advanceDays': advanceDays,
        'atDate': atDate?.millisecondsSinceEpoch,
        'label': label,
        'message': message,
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
      };

  factory Milestone.fromJson(Map<String, dynamic> json) {
    final kind = ReminderKind.values.firstWhere(
      (k) => k.name == json['kind'],
      orElse: () => ReminderKind.byDays,
    );
    // 兼容旧数据：没有 unit 字段时按「天」处理
    final unit = ReminderUnit.values.firstWhere(
      (u) => u.name == json['unit'],
      orElse: () => ReminderUnit.day,
    );
    final atMs = json['atDate'] as num?;
    return Milestone(
      kind: kind,
      days: (json['days'] as num?)?.toInt() ?? 0,
      unit: unit,
      advanceDays: (json['advanceDays'] as num?)?.toInt() ?? 0,
      atDate: atMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(atMs.toInt()),
      label: (json['label'] as String?) ?? '',
      message: (json['message'] as String?) ?? '',
      enabled: (json['enabled'] as bool?) ?? true,
      hour: (json['hour'] as num?)?.toInt(),
      minute: (json['minute'] as num?)?.toInt(),
    );
  }

  Milestone copyWith({
    ReminderKind? kind,
    int? days,
    ReminderUnit? unit,
    int? advanceDays,
    DateTime? atDate,
    String? label,
    String? message,
    bool? enabled,
    int? hour,
    int? minute,
  }) =>
      Milestone(
        kind: kind ?? this.kind,
        days: days ?? this.days,
        unit: unit ?? this.unit,
        advanceDays: advanceDays ?? this.advanceDays,
        atDate: atDate ?? this.atDate,
        label: label ?? this.label,
        message: message ?? this.message,
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
      );

  /// 列表展示用简短描述
  String describe() => switch (kind) {
        ReminderKind.byDays => switch (unit) {
            ReminderUnit.day => '第$days天',
            ReminderUnit.month => '$days个月',
            ReminderUnit.year => '$days周年',
          },
        ReminderKind.byDate =>
          atDate == null
              ? '指定日期'
              : '${atDate!.month}月${atDate!.day}日',
      };

  /// 按天/月/年计算提醒发生日期；起始日算第 1 天。
  /// 月/年按日历推进，自动处理月末（如 1月31日 +1月 → 2月末）。
  DateTime occurrenceDate(DateTime base) {
    switch (unit) {
      case ReminderUnit.day:
        return DateTime(base.year, base.month, base.day)
            .add(Duration(days: days - 1));
      case ReminderUnit.month:
        final total = base.year * 12 + (base.month - 1) + days;
        final y = total ~/ 12;
        final m = total % 12 + 1;
        final maxDay = DateTime(y, m + 1, 0).day;
        return DateTime(y, m, base.day > maxDay ? maxDay : base.day);
      case ReminderUnit.year:
        final y = base.year + days;
        final maxDay = DateTime(y, base.month + 1, 0).day;
        return DateTime(y, base.month, base.day > maxDay ? maxDay : base.day);
    }
  }

  /// 提前提醒描述：提前 N 天每天提醒 / 当天提醒
  String advanceText() => advanceDays > 0
      ? '提前${advanceDays}天每天提醒'
      : '当天提醒';

  /// 每条通知的正文：提前 N 天时每天提示「还有几天」，
  /// 当天（含指定日期）提示「就是今天」。与 [reminderDates] 顺序一一对应。
  List<String> reminderBodies(String title, {EventType? type}) {
    final custom = message.trim();
    final node = label.isEmpty ? describe() : label;
    final base = custom.isNotEmpty
        ? custom
        : switch (kind) {
            ReminderKind.byDays =>
              type == EventType.countUp ? '快到$node了' : '$node要到了',
            ReminderKind.byDate => '$node到了',
          };
    if (kind == ReminderKind.byDate || advanceDays <= 0) {
      return ['$base，就是今天 ✨'];
    }
    return [
      for (var left = advanceDays; left >= 1; left--)
        '$base，还有 $left 天',
    ];
  }

  /// 该节点实际需要安排通知的所有日期。
  /// - 指定日期：仅该日期一次
  /// - 当天提醒（advanceDays=0）：仅目标日一次
  /// - 提前 N 天：目标日前第 N 天起每天一次，直到目标日前 1 天（目标日当天不提醒）
  List<DateTime> reminderDates(DateTime base) {
    if (kind == ReminderKind.byDate) {
      return atDate == null ? <DateTime>[] : [_dayOnly(atDate!)];
    }
    final target = occurrenceDate(base);
    if (advanceDays <= 0) return [_dayOnly(target)];
    final dates = <DateTime>[];
    for (var i = advanceDays; i >= 1; i--) {
      dates.add(_dayOnly(target.subtract(Duration(days: i))));
    }
    return dates;
  }

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}

/// 新规范：提醒为用户主动添加，默认没有任何预填项。
List<Milestone> defaultMilestones() => <Milestone>[];

@collection
class DayEvent {
  Id id = Isar.autoIncrement;

  late String title;
  late DateTime targetDate;

  @enumerated
  late EventType type;

  @enumerated
  late RepeatMode repeat;

  late bool isLunar;
  late bool pinned;
  late int createdAt;

  /// 生日模式：只取月日为模板，按当前年份动态换算目标日并逐年循环。
  /// 开启后阳历卡片只显示阳历，农历卡片显示农历+今年对应阳历。
  bool isBirthday = false;

  /// 是否展示在桌面小组件（全局最多一个，保存时互斥处理）
  bool showInWidget = false;

  String? note;

  /// 该纪念日卡片单独使用的背景图（替换原「附加照片」）
  String? bgImagePath;

  /// 里程碑提醒节点，JSON 数组。空串表示旧数据，读取时回退为默认节点。
  String milestoneJson = '';

  // 模板切换已废弃，此字段仅为兼容旧数据保留
  String templateId = '';

  @ignore
  List<Milestone> get milestones {
    if (milestoneJson.trim().isEmpty) return defaultMilestones();
    try {
      final decoded = jsonDecode(milestoneJson);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(Milestone.fromJson)
            .toList();
      }
    } catch (_) {}
    return defaultMilestones();
  }

  set milestones(List<Milestone> value) =>
      milestoneJson = jsonEncode(value.map((m) => m.toJson()).toList());

  /// 是否配置了任何提醒节点
  @ignore
  bool get hasReminders => milestones.any((m) => m.enabled);

  DayEvent();

  /// 给桌面小组件用的精简 JSON 映射
  Map<String, dynamic> toWidgetMap() => {
        'id': id,
        'title': title,
        'type': type.name,
        'date': targetDate.toString().substring(0, 10),
        'pinned': pinned,
        'template': templateId,
      };
}
