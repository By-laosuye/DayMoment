import 'dart:io';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import '../core/constants.dart';
import '../core/utils/date_utils.dart';
import '../data/models/day_event.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  static const channelId = 'daymoment_reminder';
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: (details) {
        debugPrint('notification tap: ${details.payload}');
      },
    );

    // 关键：timezone 包默认按 UTC 解释时间，若不设置为设备本地时区，
    // zonedSchedule 安排的通知会偏移 8 小时，表现为「提醒没有生效」。
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
      debugPrint('通知时区已设置为 $name');
    } catch (e) {
      debugPrint('读取设备时区失败，回退为 Asia/Shanghai：$e');
      tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
    }

    if (Platform.isAndroid) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      // Android 13+ 运行时申请通知权限
      await androidImpl?.requestNotificationsPermission();
      // Android 8+ 必须显式创建通知渠道，否则通知会被系统丢弃
      await androidImpl?.createNotificationChannel(const AndroidNotificationChannel(
        channelId, '纪念日提醒',
        description: '纪念日前提醒',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ));
    }
  }

  /// 系统通知权限是否已开启（Android 13+）
  Future<bool> hasPermission() async {
    if (!Platform.isAndroid) return true;
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await impl?.areNotificationsEnabled() ?? true;
  }

  /// 申请通知权限；已授予时直接返回 true
  Future<bool> ensurePermission() async {
    if (await hasPermission()) return true;
    if (!Platform.isAndroid) return false;
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await impl?.requestNotificationsPermission() ?? false;
  }

  Future<void> scheduleForEvent({
    required int id,
    required String title,
    required DateTime date,
    required TimeOfDay time,
    required RepeatMode repeat,
  }) async {
    const android = AndroidNotificationDetails(
      channelId, '纪念日提醒',
      channelDescription: '纪念日前提醒',
      importance: Importance.high,
      priority: Priority.high,
    );
    Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id,
          title,
          '快到了，别忘了这个重要的日子 ✨',
          _nextOccurrence(date, time, repeat),
          const NotificationDetails(android: android),
          androidScheduleMode: mode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: switch (repeat) {
            RepeatMode.yearly => DateTimeComponents.dayOfMonthAndTime,
            RepeatMode.monthly => DateTimeComponents.dayOfMonthAndTime,
            _ => null,
          },
          payload: '/detail/$id',
        );

    // Android 12+ 需要精确闹钟授权；未授权时降级为不精确模式，
    // 保证提醒功能可用，且不会因异常打断保存流程。
    try {
      await schedule(AndroidScheduleMode.exactAllowWhileIdle);
    } catch (_) {
      try {
        await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
      } catch (_) {
        debugPrint('通知安排失败，已跳过（不影响纪念日保存）');
      }
    }
  }

  tz.TZDateTime _nextOccurrence(
      DateTime date, TimeOfDay time, RepeatMode repeat) {
    final now = tz.TZDateTime.now(tz.local);
    var year = now.year;
    var month = date.month;
    var day = date.day;
    if (repeat == RepeatMode.yearly && DateTime(year, month, day).isBefore(now)) {
      year += 1;
    }
    var scheduled = tz.TZDateTime(
      tz.local, year, month, day, time.hour, time.minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// 自定义提醒节点：支持提前 N 天每天提醒（多个通知）。
  /// [ids] 与 [dates] 一一对应，每个日期一个通知 ID。
  /// 返回实际安排成功的通知条数（过去日期会被跳过）。
  Future<int> scheduleMilestone({
    required List<int> ids,
    required String title,
    required List<DateTime> dates,
    required TimeOfDay time,
    required String label,
    List<String>? bodies,
  }) async {
    const android = AndroidNotificationDetails(
      channelId, '纪念日提醒',
      channelDescription: '纪念日前提醒',
      importance: Importance.high,
      priority: Priority.high,
    );
    if (!await hasPermission()) {
      debugPrint('通知权限未开启，跳过 ${dates.length} 条提醒安排');
      return 0;
    }
    final now = tz.TZDateTime.now(tz.local);
    var scheduledCount = 0;
    for (var i = 0; i < dates.length && i < ids.length; i++) {
      final d = dates[i];
      final scheduled = tz.TZDateTime(
        tz.local, d.year, d.month, d.day, time.hour, time.minute);
      if (scheduled.isBefore(now)) {
        debugPrint('跳过已过期提醒 #${ids[i]}: $scheduled');
        continue;
      }

      Future<void> fire(AndroidScheduleMode mode) => _plugin.zonedSchedule(
            ids[i],
            // 标题直接展示事件与节点，正文用温暖短句；
            // 顶部「DayMoment · 现在」由系统按应用名生成，无法也不必在标题里重复
            '$title · $label',
            (bodies != null && i < bodies.length)
                ? bodies[i]
                : '别忘了这个重要的日子 ✨',
            scheduled,
            const NotificationDetails(android: android),
            androidScheduleMode: mode,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: '/detail/${ids[i] ~/ 1000}',
          );
      try {
        await fire(AndroidScheduleMode.exactAllowWhileIdle);
        scheduledCount++;
        debugPrint('已安排精确提醒 #${ids[i]} @ $scheduled (${tz.local.name})');
      } catch (e) {
        debugPrint('精确提醒安排失败，尝试不精确模式：$e');
        try {
          await fire(AndroidScheduleMode.inexactAllowWhileIdle);
          scheduledCount++;
          debugPrint('已安排普通提醒 #${ids[i]} @ $scheduled');
        } catch (e2) {
          debugPrint('通知安排失败 #${ids[i]}：$e2');
        }
      }
    }
    debugPrint('本次共安排 $scheduledCount 条提醒');
    return scheduledCount;
  }

  Future<void> cancel(int id) => _plugin.cancel(id);
  Future<void> cancelAll() => _plugin.cancelAll();

  /// 当前已安排（待触发）的通知条数，供设置页展示开关效果。
  Future<int> pendingCount() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  /// 根据「通知提醒」开关与现有纪念日，整体重建通知安排。
  /// 关闭时清空全部提醒；开启时按每个事件的里程碑重新安排。
  /// 返回实际安排的通知条数。
  Future<int> rescheduleAll({
    required List<DayEvent> events,
    required bool enabled,
  }) async {
    await cancelAll();
    if (!enabled) return 0;
    const maxMilestoneSlots = 10;
    const maxAdvanceSlots = 20;
    var total = 0;
    for (final event in events) {
      final milestones = event.milestones;
      for (var i = 0; i < milestones.length && i < maxMilestoneSlots; i++) {
        final m = milestones[i];
        if (!m.enabled) continue;
        // 生日模式按动态目标日安排；普通事件沿用原始 targetDate
        final base = event.isBirthday ? currentTargetDate(event) : event.targetDate;
        final dates = m.reminderDates(base);
        if (dates.isEmpty) continue;
        final ids = [
          for (var j = 0; j < dates.length && j < maxAdvanceSlots; j++)
            event.id * 1000 + i * 100 + j,
        ];
        total += await scheduleMilestone(
          ids: ids,
          title: event.title,
          dates: dates.sublist(0, ids.length),
          time: TimeOfDay(hour: m.hour ?? 8, minute: m.minute ?? 0),
          label: m.label.isEmpty ? m.describe() : m.label,
          bodies: m.reminderBodies(event.title, type: event.type),
        );
      }
    }
    return total;
  }
}
