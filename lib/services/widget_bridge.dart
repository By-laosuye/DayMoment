import 'dart:convert';
import 'package:flutter/services.dart' show MethodChannel, MissingPluginException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daymoment/core/utils/date_utils.dart';
import 'package:daymoment/providers/event_providers.dart';

class WidgetBridge {
  static const MethodChannel _channel = MethodChannel('com.daymoment/widget');

  /// 事件变更后同步数据给原生 Widget
  static Future<void> sync(WidgetRef ref) async {
    final events = await ref.read(repositoryProvider).getAll();
    final now = DateTime.now();
    final sorted = sortEvents(events, now: now);
    final list = sorted.map((e) => {
          'id': e.id,
          'title': e.title,
          'type': e.type.name,
          'date': formatDate(e.targetDate),
          'days': displayDays(e, now: now),
          'pinned': e.pinned,
        }).toList();
    try {
      await _channel.invokeMethod('updateWidgetData', {'events': jsonEncode(list)});
    } on MissingPluginException {
      // 模拟器 / 未配置原生模块时忽略
    }
  }
}

/// 便捷 Provider：保存/删除后调用
final widgetSyncProvider = Provider<Future<void> Function(WidgetRef)>((ref) {
  return WidgetBridge.sync;
});
