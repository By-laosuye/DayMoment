import 'dart:convert';
import 'package:flutter/services.dart' show MethodChannel, MissingPluginException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daymoment/core/constants.dart';
import 'package:daymoment/core/utils/date_utils.dart';
import 'package:daymoment/data/models/day_event.dart';
import 'package:daymoment/providers/event_providers.dart';

class WidgetBridge {
  static const MethodChannel _channel = MethodChannel('com.daymoment/widget');

  /// 把事件数据同步给原生 Widget：
  /// - one：1×1 显示「展示在桌面组件」选中的那一个（最多一个）
  /// - upcoming：4×2 显示「即将到来」——倒计时目标日 + 自定义提醒节点，
  ///   统一按距离今天天数升序，取最近 3 个
  static Future<void> syncEvents(List<DayEvent> events) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // ---------- 1×1：选中的那一个 ----------
    Map<String, dynamic> one = {};
    final selected = events.where((e) => e.showInWidget).toList();
    if (selected.isNotEmpty) {
      final e = selected.first;
      one = {
        'title': e.title,
        'type': e.type.name,
        'date': formatDate(e.targetDate),
        'days': displayDays(e, now: now),
      };
    }

    // ---------- 4×2：即将到来 ----------
    // 候选池：每条带 priority（0=提醒节点/倒计时目标日，1=其他日子计数补足）
    final candidates = <Map<String, dynamic>>[];
    for (final e in events) {
      // 倒计时目标日
      if (e.type == EventType.countdown) {
        final d = displayDays(e, now: now);
        if (d >= 0) {
          candidates.add({
            'title': e.title,
            'label': '倒计时',
            'kind': 'cd',
            'date': formatDate(today.add(Duration(days: d))),
            'days': d,
            '_priority': 0,
          });
        }
      }
      // 自定义提醒节点（只取距离现在最近的一次，且未来）
      for (final m in e.milestones.where((m) => m.enabled)) {
        final occ = _nextMilestoneDate(e, m, now);
        if (occ == null) continue;
        final d = daysBetween(today, occ);
        if (d < 0) continue;
        candidates.add({
          'title': e.title,
          'label': m.describe(),
          'kind': 'ms',
          'date': formatDate(occ),
          'days': d,
          '_priority': 0,
        });
      }
      // 其他日子的计数（补足用，priority=1）：倒计时=剩余天数，正向=累计天数
      final d = displayDays(e, now: now);
      candidates.add({
        'title': e.title,
        'label': e.type == EventType.countUp ? '累计' : '倒计时',
        'kind': e.type == EventType.countUp ? 'up' : 'cd',
        'date': e.type == EventType.countUp
            ? formatDate(e.targetDate)
            : formatDate(today.add(Duration(days: d < 0 ? 0 : d))),
        'days': d < 0 ? 0 : d,
        '_priority': 1,
      });
    }

    // 去重：同一(title+days)只保留 priority 最小、kind 更具体的一条
    final dedup = <String, Map<String, dynamic>>{};
    for (final c in candidates) {
      final key = '${c['title']}|${c['days']}';
      final exist = dedup[key];
      if (exist == null ||
          (c['_priority'] as int) < (exist['_priority'] as int)) {
        dedup[key] = c;
      }
    }
    final upcoming = dedup.values.toList();

    // 排序：提醒/倒计时优先，再按天数升序；同类内天数少的在前
    upcoming.sort((a, b) {
      final pa = a['_priority'] as int, pb = b['_priority'] as int;
      if (pa != pb) return pa.compareTo(pb);
      return (a['days'] as int).compareTo(b['days'] as int);
    });

    // 若不足 3 个，用剩余事件继续补足（允许同天数不同事件）
    if (upcoming.length < 3) {
      final used = upcoming.map((c) => c['title'] as String).toSet();
      for (final e in events) {
        if (upcoming.length >= 3) break;
        if (used.contains(e.title)) continue;
        final d = displayDays(e, now: now);
        upcoming.add({
          'title': e.title,
          'label': e.type == EventType.countUp ? '累计' : '倒计时',
          'kind': e.type == EventType.countUp ? 'up' : 'cd',
          'date': e.type == EventType.countUp
              ? formatDate(e.targetDate)
              : formatDate(today.add(Duration(days: d < 0 ? 0 : d))),
          'days': d < 0 ? 0 : d,
          '_priority': 1,
        });
        used.add(e.title);
      }
    }

    final top = upcoming.take(3).map((m) {
      final copy = Map<String, dynamic>.from(m);
      copy.remove('_priority');
      return copy;
    }).toList();

    try {
      await _channel.invokeMethod('updateWidgetData', {
        'one': jsonEncode(one),
        'upcoming': jsonEncode(top),
      });
    } on MissingPluginException {
      // 模拟器 / 未配置原生模块时忽略
    }
  }

  /// 提醒节点下一次发生的日期；已过去且事件按年/月重复时滚动到未来。
  static DateTime? _nextMilestoneDate(DayEvent e, Milestone m, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    DateTime occ;
    if (m.kind == ReminderKind.byDate) {
      if (m.atDate == null) return null;
      occ = DateTime(m.atDate!.year, m.atDate!.month, m.atDate!.day);
    } else {
      occ = m.occurrenceDate(e.targetDate);
    }
    if (!occ.isBefore(today)) return occ;
    // 已过去：按事件重复规则滚动
    if (e.repeat != RepeatMode.yearly && e.repeat != RepeatMode.monthly) {
      return null;
    }
    var guard = 0;
    while (occ.isBefore(today) && guard < 1200) {
      occ = _advanceByRepeat(occ, e.repeat);
      guard++;
    }
    return occ.isBefore(today) ? null : occ;
  }

  static DateTime _advanceByRepeat(DateTime d, RepeatMode r) {
    if (r == RepeatMode.monthly) {
      final total = d.year * 12 + (d.month - 1) + 1;
      final y = total ~/ 12;
      final m = total % 12 + 1;
      final maxDay = DateTime(y, m + 1, 0).day;
      return DateTime(y, m, d.day > maxDay ? maxDay : d.day);
    }
    final y = d.year + 1;
    final maxDay = DateTime(y, d.month + 1, 0).day;
    return DateTime(y, d.month, d.day > maxDay ? maxDay : d.day);
  }

  /// 事件变更后从仓储重新读取并同步（保存/删除后使用）
  static Future<void> sync(WidgetRef ref) async {
    final events = await ref.read(repositoryProvider).getAll();
    await syncEvents(events);
  }
}

/// 便捷 Provider：保存/删除后调用
final widgetSyncProvider = Provider<Future<void> Function(WidgetRef)>((ref) {
  return WidgetBridge.sync;
});
