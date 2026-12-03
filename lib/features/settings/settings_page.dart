import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/settings/settings_store.dart';
import '../../providers/event_providers.dart';
import '../../providers/service_providers.dart';
import '../../providers/settings_providers.dart';
import '../../shared/widgets/wood_background.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(settingsStoreProvider);
    // 直接 watch 这几个 provider，切换后显示值能实时同步（invalidate 时一并刷新）
    final bgStyle = ref.watch(bgStyleProvider);
    final fontScale = ref.watch(fontScaleProvider);
    final notify = ref.watch(notifyProvider);
    final showLunar = ref.watch(showLunarProvider);
    return Scaffold(
      body: WoodBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: Row(children: [
                  _circleBtn(Icons.arrow_back_ios_new, () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  }),
                  const SizedBox(width: 16),
                  const Text('设置',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 4),
                      // 分组一：偏好设置
                      _groupCard(context, [
                        _SectionLabel('偏好设置'),
                        _row(Icons.notifications_outlined, '通知提醒', null,
                          toggle: notify,
                          onToggle: (v) async {
                            await store.setNotify(v);
                            ref.invalidate(notifyProvider);
                            final notifications =
                                ref.read(notificationServiceProvider);
                            late final String message;
                            if (!v) {
                              final before = await notifications.pendingCount();
                              await notifications.cancelAll();
                              message = before > 0
                                  ? '已关闭提醒，取消了 $before 条待触发通知'
                                  : '已关闭提醒（当前没有待触发通知）';
                            } else {
                              final allowed =
                                  await notifications.ensurePermission();
                              if (!allowed) {
                                message = '已开启提醒，但系统通知权限未开启，请在系统设置中允许 DayMoment 发送通知';
                              } else {
                                final events =
                                    await ref.read(repositoryProvider).getAll();
                                final count = await notifications.rescheduleAll(
                                    events: events, enabled: true);
                                message = count > 0
                                    ? '已开启提醒，为现有纪念日安排了 $count 条通知'
                                    : '已开启提醒，但当前没有可安排的通知（请检查提醒节点日期是否在未来）';
                              }
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(message),
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            }
                          },
                          subtitle: notify
                              ? '已开启 · 按提醒节点推送'
                              : '已关闭 · 不推送任何提醒'),
                        _row(Icons.calendar_today_outlined, '农历显示', null,
                          toggle: showLunar,
                          onToggle: (v) async {
                            await store.setShowLunar(v);
                            ref.invalidate(showLunarProvider);
                          },
                          subtitle: showLunar
                              ? '已开启 · 新增可选农历，农历事件显示农历日期'
                              : '已关闭 · 仅阳历'),
                        _row(Icons.date_range_outlined, '日期格式', store.dateFormat),
                        _row(Icons.text_fields_outlined, '字体大小', _fontLabel(fontScale),
                          onTap: () => _showFontSheet(context, ref, store)),
                        _row(Icons.palette_outlined, '背景配色', SettingsStore.bgStyles[bgStyle] ?? '原木纹',
                          onTap: () => _showBgSheet(context, ref, store)),
                      ]),
                      const SizedBox(height: 16),
                      // 分组二：组件与数据
                      _groupCard(context, [
                        _SectionLabel('组件与数据'),
                        _row(Icons.widgets_outlined, '桌面小组件', '添加方式',
                          onTap: () => _showWidgetTip(context)),
                      ]),
                      const SizedBox(height: 22),
                      // 关于按钮
                      GestureDetector(
                        onTap: () => _showAbout(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            color: AppColors.paperOf(context),
                            borderRadius: BorderRadius.circular(AppShadows.cardRadius),
                            boxShadow: AppShadows.soft,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.info_outline_rounded, size: 17,
                                color: AppColors.orangeDark),
                              const SizedBox(width: 8),
                              const Text('关于 DayMoment',
                                style: TextStyle(fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 42, height: 42,
            alignment: Alignment.center,
            child: Icon(icon, size: 24, color: AppColors.ink),
          ),
        ),
      );

  /// 自定义「关于」弹窗（轻拟物风格，替代系统自带丑陋弹框）
  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.sheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppShadows.cardRadius)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppColors.cream, AppColors.orange]),
                borderRadius: BorderRadius.circular(22),
                boxShadow: AppShadows.fab),
              child: const Icon(Icons.favorite_rounded,
                size: 34, color: Colors.white),
            ),
            const SizedBox(height: 14),
            const Text('DayMoment',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800,
                color: AppColors.ink)),
            const SizedBox(height: 4),
            Text('版本 $appVersion ($appBuild)',
              style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
            const SizedBox(height: 14),
            const Text('把日子，翻成温柔的一页。',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                color: AppColors.orangeDark)),
            const SizedBox(height: 4),
            const Text('数据仅存本机，安心记录每一个值得记住的日子。',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: AppColors.inkMuted, height: 1.5)),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.paper2,
                borderRadius: BorderRadius.circular(AppShadows.innerRadius)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.policy_outlined, size: 16, color: AppColors.orangeDark),
                  const SizedBox(width: 6),
                  const Text('开源许可', style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w700, color: AppColors.ink)),
                ]),
                const SizedBox(height: 8),
                const Text(
                  '本应用使用的 Flutter、Dart 及第三方依赖均遵循其各自的开源许可证（BSD / Apache-2.0 / MIT）。'
                  '应用代码与数据仅供个人使用，未经许可不得用于商业用途。',
                  style: TextStyle(fontSize: 10.5, color: AppColors.inkSub, height: 1.6)),
              ]),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity, height: 44,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.pop(ctx),
                  borderRadius: BorderRadius.circular(AppShadows.pill),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.cream, AppColors.orange]),
                      borderRadius: BorderRadius.circular(AppShadows.pill),
                      boxShadow: AppShadows.fab),
                    child: const Text('好的', style: TextStyle(fontSize: 14,
                      fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  /// 桌面小组件添加说明（原生已提供 2×1 / 4×2 两种尺寸）
  void _showWidgetTip(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.sheet,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShadows.cardRadius)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.widgets_outlined,
                  size: 26, color: AppColors.orangeDark),
            ),
            const SizedBox(height: 12),
            const Text('添加桌面小组件',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800,
                    color: AppColors.ink)),
            const SizedBox(height: 10),
            const Text(
              '1. 回到手机桌面，长按空白处\n'
              '2. 选择「小组件 / 窗口小工具」\n'
              '3. 找到 DayMoment，选择 2×1 或 4×2 尺寸\n'
              '4. 拖到桌面即可，数据会自动同步',
              style: TextStyle(fontSize: 12.5, height: 1.8,
                  color: AppColors.inkSub),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 44,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.pop(ctx),
                  borderRadius: BorderRadius.circular(AppShadows.pill),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppColors.cream, AppColors.orange]),
                      borderRadius: BorderRadius.circular(AppShadows.pill),
                      boxShadow: AppShadows.fab),
                    child: const Text('知道了',
                        style: TextStyle(fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  /// 四档字号：小 / 标准 / 大 / 超大（用区间判断，避免浮点相等问题）
  String _fontLabel(double scale) {
    if (scale <= 0.92) return '小';
    if (scale <= 1.07) return '标准';
    if (scale <= 1.22) return '大';
    return '超大';
  }

  /// 字体大小选择弹窗
  void _showFontSheet(BuildContext context, WidgetRef ref, SettingsStore store) {
    const options = [
      ('小', '小巧精致', 0.85),
      ('标准', '舒适阅读', 1.0),
      ('大', '清晰易读', 1.15),
      ('超大', '大字模式', 1.3),
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.sheet,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 12),
            Container(width: 44, height: 4,
              decoration: BoxDecoration(color: AppColors.apricot,
                  borderRadius: BorderRadius.circular(99))),
            const SizedBox(height: 16),
            const Text('字体大小',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                color: AppColors.ink)),
            const SizedBox(height: 4),
            const Text('选择适合你的阅读字号',
              style: TextStyle(fontSize: 11, color: AppColors.inkMuted)),
            const SizedBox(height: 14),
            for (final (label, sub, value) in options)
              _fontOption(ctx, ref, store, label, sub, value),
            const SizedBox(height: 6),
          ]),
        ),
      ),
    );
  }

  Widget _fontOption(BuildContext ctx, WidgetRef ref, SettingsStore store,
      String label, String sub, double value) {
    final selected = store.fontScale == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: GestureDetector(
        onTap: () async {
          await store.setFontScale(value);
          ref.invalidate(fontScaleProvider);
          if (ctx.mounted) Navigator.pop(ctx);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySoft : AppColors.paper2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.orange : AppColors.divider,
              width: selected ? 2 : 1),
          ),
          child: Row(children: [
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 15 * value,
                  fontWeight: FontWeight.w700, color: AppColors.ink)),
                const SizedBox(height: 2),
                Text(sub, style: const TextStyle(fontSize: 11,
                  color: AppColors.inkMuted)),
              ],
            )),
            if (selected)
              const Icon(Icons.check_circle_rounded,
                size: 22, color: AppColors.orangeDark),
          ]),
        ),
      ),
    );
  }

  /// 背景配色选择弹窗（木纹 + 纯色）
  void _showBgSheet(BuildContext context, WidgetRef ref, SettingsStore store) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.sheet,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 12),
            Container(width: 44, height: 4,
              decoration: BoxDecoration(color: AppColors.apricot,
                  borderRadius: BorderRadius.circular(99))),
            const SizedBox(height: 16),
            const Text('背景配色',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                color: AppColors.ink)),
            const SizedBox(height: 4),
            const Text('默认原木纹，也可选择柔和纯色',
              style: TextStyle(fontSize: 11, color: AppColors.inkMuted)),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              mainAxisSpacing: 14,
              crossAxisSpacing: 12,
              childAspectRatio: 0.82,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                for (final entry in SettingsStore.bgStyles.entries)
                  _bgOption(ctx, ref, store, entry.key, entry.value),
              ],
            ),
            const SizedBox(height: 8),
          ]),
        ),
      ),
    );
  }

  Widget _bgOption(BuildContext ctx, WidgetRef ref, SettingsStore store,
      String key, String name) {
    final selected = store.bgStyle == key;
    final swatch = key == 'wood'
        ? const LinearGradient(colors: [Color(0xFFF2DAB8), Color(0xFFE7C79A)])
        : null;
    final solid = SettingsStore.bgColors[key];
    return GestureDetector(
      onTap: () async {
        await store.setBgStyle(key);
        ref.invalidate(bgStyleProvider);
        if (ctx.mounted) Navigator.pop(ctx);
      },
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: swatch,
              color: solid != null ? Color(solid) : null,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.orange : AppColors.divider,
                width: selected ? 2.5 : 1.2),
              boxShadow: selected ? AppShadows.small : null,
            ),
            child: key == 'wood'
                ? const Icon(Icons.blur_on, size: 28, color: Color(0xFF9C7548))
                : (selected
                    ? const Icon(Icons.check_rounded,
                        size: 24, color: Color(0xFF9C8B7C))
                    : null),
            alignment: Alignment.center,
          ),
        ),
        const SizedBox(height: 6),
        Text(name, style: TextStyle(fontSize: 11,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
          color: selected ? AppColors.orangeDark : AppColors.inkSub)),
      ]),
    );
  }

  /// 分组卡片
  Widget _groupCard(BuildContext context, List<Widget> children) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.paperOf(context),
          borderRadius: BorderRadius.circular(AppShadows.cardRadius),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );

  Widget _row(IconData icon, String label, String? value,
      {VoidCallback? onTap, bool? toggle, ValueChanged<bool>? onToggle,
      String? subtitle}) {
    Widget trailing;
    if (toggle != null) {
      trailing = SizedBox(
        width: 44, height: 24,
        // 开关本身只负责显示；整行点击由外层 InkWell 处理，避免双重切换
        child: IgnorePointer(
          ignoring: true,
          child: Switch(
            value: toggle,
            onChanged: (_) {},
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      );
    } else {
      trailing = Row(mainAxisSize: MainAxisSize.min, children: [
        Text(value ?? '', style: const TextStyle(
          fontSize: 12, color: AppColors.inkMuted)),
        if (onTap != null)
          const Icon(Icons.chevron_right, size: 16, color: AppColors.inkMuted),
      ]);
    }
    return InkWell(
      onTap: onTap ?? (toggle != null ? () => onToggle?.call(!toggle) : null),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 16, color: AppColors.orangeDark),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(
                fontSize: 13.5, fontWeight: FontWeight.w600,
                color: AppColors.ink)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(
                  fontSize: 10, color: AppColors.inkMuted)),
              ],
            ],
          )),
          trailing,
        ]),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 6),
        child: Text(text,
          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700,
            letterSpacing: 1.2, color: AppColors.mutedOf(context))),
      );
}
