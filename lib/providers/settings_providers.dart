import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daymoment/data/settings/settings_store.dart';

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('override in main.dart'),
);

final themeModeProvider = Provider<ThemeMode>((ref) {
  final v = ref.watch(settingsStoreProvider).themeMode;
  return switch (v) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

final showLunarProvider = Provider<bool>(
  (ref) => ref.watch(settingsStoreProvider).showLunar);

/// 通知提醒总开关：关闭后不安排任何本地通知
final notifyProvider = Provider<bool>(
  (ref) => ref.watch(settingsStoreProvider).notify);

/// 字体缩放：1.0=标准
final fontScaleProvider = Provider<double>(
  (ref) => ref.watch(settingsStoreProvider).fontScale);

/// 背景风格：wood=木纹，其余为纯色 key
final bgStyleProvider = Provider<String>(
  (ref) => ref.watch(settingsStoreProvider).bgStyle);

/// 首页视图模式：true=大图卡片，false=简洁列表
final homeCardViewProvider =
    NotifierProvider<HomeCardViewNotifier, bool>(HomeCardViewNotifier.new);

class HomeCardViewNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsStoreProvider).homeCardView;

  Future<void> toggle(bool value) async {
    state = value;
    await ref.read(settingsStoreProvider).setHomeCardView(value);
  }
}
