import 'dart:io';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../core/constants.dart';
import '../data/models/day_event.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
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
    if (Platform.isAndroid) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      // Android 13+ 运行时申请通知权限
      await androidImpl?.requestNotificationsPermission();
    }
  }

  Future<void> scheduleForEvent({
    required int id,
    required String title,
    required DateTime date,
    required TimeOfDay time,
    required RepeatMode repeat,
  }) async {
    const android = AndroidNotificationDetails(
      'daymoment_reminder', '纪念日提醒',
      channelDescription: '纪念日前提醒',
      importance: Importance.high,
      priority: Priority.high,
    );
    Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id,
          'DayMoment 提醒',
          '$title 快到了，别忘了这个重要的日子',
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
  }) async {
    const android = AndroidNotificationDetails(
      'daymoment_reminder', '纪念日提醒',
      channelDescription: '纪念日前提醒',
      importance: Importance.high,
      priority: Priority.high,
    );
    final now = tz.TZDateTime.now(tz.local);
    var scheduledCount = 0;
    for (var i = 0; i < dates.length && i < ids.length; i++) {
      final d = dates[i];
      final scheduled = tz.TZDateTime(
        tz.local, d.year, d.month, d.day, time.hour, time.minute);
      if (scheduled.isBefore(now)) continue;

      Future<void> fire(AndroidScheduleMode mode) => _plugin.zonedSchedule(
            ids[i],
            'DayMoment 提醒',
            '$title · $label 到了',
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
      } catch (_) {
        try {
          await fire(AndroidScheduleMode.inexactAllowWhileIdle);
          scheduledCount++;
        } catch (_) {}
      }
    }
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
        final dates = m.reminderDates(event.targetDate);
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
        );
      }
    }
    return total;
  }
}
