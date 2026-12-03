import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/day_event.dart';
import '../../providers/event_providers.dart';
import '../../providers/settings_providers.dart';
import '../../services/share_service.dart';
import '../../services/widget_bridge.dart';
import '../../shared/widgets/big_number.dart';
import '../../shared/widgets/capsule_button.dart';
import '../../shared/widgets/export_card.dart';
import '../../shared/widgets/wood_background.dart';

class DetailPage extends ConsumerStatefulWidget {
  final int id;
  const DetailPage({super.key, required this.id});

  @override
  ConsumerState<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends ConsumerState<DetailPage> {
  final GlobalKey _cardKey = GlobalKey();
  final GlobalKey _exportKey = GlobalKey();

  /// 返回首页：优先沿路由栈 pop 回主页（保留主页在栈底，手势返回才不会直接退出 App）；
  /// 仅当详情是根页面（如通知 payload 直达）时才用 go 重建主页。
  void _backToHome(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(sortedEventsProvider);
    final showLunar = ref.watch(showLunarProvider);
    final index = events.indexWhere((e) => e.id == widget.id);

    if (index < 0) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => context.go('/'),
            child: const Text('日子不存在，返回首页'),
          ),
        ),
      );
    }

    final event = events[index];
    return Scaffold(
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          WoodBackground(
            child: SafeArea(
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(children: [
                    _circleBtn(Icons.arrow_back_ios_new, () => _backToHome(context)),
                    const SizedBox(width: 16),
                    const Text('纪念日详情',
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700,
                          color: AppColors.ink)),
                    const Spacer(),
                    _circleBtn(Icons.more_horiz, () => _showMore(context, event)),
                  ]),
                ),
                Expanded(
                  child: PageView.builder(
                    itemCount: events.length,
                    controller: PageController(initialPage: index),
                    onPageChanged: (i) => context.replace('/detail/${events[i].id}'),
                    itemBuilder: (_, i) => SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 100),
                      child: _buildEvent(context, events[i], showLunar),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          // 离屏渲染 DaysMatter 风格导出卡片（分享/存图用）
          Positioned(
            left: -10000,
            top: 0,
            child: RepaintBoundary(
              key: _exportKey,
              child: ExportCard(event: event),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppShadows.small,
            ),
            child: Icon(icon, size: 20, color: AppColors.ink),
          ),
        ),
      );

  Widget _buildEvent(BuildContext context, DayEvent event, bool showLunar) {
    final days = displayDays(event);
    final isCountdown = event.type == EventType.countdown;
    final label = isCountdown && days == 0 ? '就是今天' : '$days';
    final reminders = event.milestones.where((m) => m.enabled).toList();
    final bg = event.bgImagePath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
      // 倒计时主卡
      RepaintBoundary(
        key: event.id == widget.id ? _cardKey : null,
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 6, 14, 12),
          decoration: BoxDecoration(
            color: AppColors.paperOf(context),
            borderRadius: BorderRadius.circular(AppShadows.cardRadius),
            boxShadow: AppShadows.soft,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppShadows.cardRadius),
            child: Stack(children: [
              if (bg != null && bg.isNotEmpty)
                Positioned.fill(child: Opacity(
                  opacity: 0.45,
                  child: Image.file(io.File(bg), fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox()),
                )),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                const SizedBox(height: 26),
                Text(isCountdown ? '距离${event.title}还有' : '${event.title} · 已经',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13,
                      color: AppColors.mutedOf(context))),
                const SizedBox(height: 8),
                // 直接进入最终值，无 0→N 跳动
                Center(
                  child: label == '就是今天'
                      ? Text('就是今天',
                          style: TextStyle(fontSize: 40,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context)))
                      : BigNumber(
                          value: days,
                          fontSize: 88,
                          color: AppColors.inkOf(context)),
                ),
                Text('天', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedOf(context))),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppShadows.pill),
                    ),
                    child: Text(eventDateText(event, showLunar: showLunar),
                        style: const TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.orangeDark)),
                  ),
                ),
                const SizedBox(height: 26),
              ]),
              if (event.pinned)
                Positioned(
                  top: 16, right: 18,
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.push_pin_rounded,
                        size: 20, color: AppColors.orangeDark),
                  ),
                ),
            ]),
          ),
        ),
      ),
      // 信息面板
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 14),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.paperOf(context),
          borderRadius: BorderRadius.circular(AppShadows.cardRadius),
          boxShadow: AppShadows.soft,
        ),
        child: Column(children: [
          _infoRow('日历类型', event.isLunar ? '农历' : '阳历'),
          _infoRow('起始日期', eventDateText(event, showLunar: showLunar)),
          _infoRow('计时方式', isCountdown ? '倒计时' : '正向计时'),
          _infoRow(
            '自定义提醒',
            reminders.isEmpty
                ? '未设置'
                : reminders
                    .map((m) => '${m.describe()} · ${m.advanceText()}${_reminderTime(m)}')
                    .join('、'),
          ),
          _infoRow('卡片背景图',
            bg == null || bg.isEmpty ? '未设置' : '已设置'),
          _infoRow('备注', event.note ?? '—'),
        ]),
      ),
      const SizedBox(height: 22),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(children: [
          Expanded(child: CapsuleButton(
            label: '分享卡片', expanded: true,
            onTap: () => ShareService.shareCard(_exportKey, event))),
          const SizedBox(width: 12),
          Expanded(child: CapsuleButton(
            label: '编辑', outlined: true, expanded: true,
            onTap: () => context.push('/edit/${event.id}'))),
        ]),
      ),
    ]);
  }

  /// 提醒节点的时间，格式为 HH:mm（未设置时兼容旧数据不显示）
  String _reminderTime(Milestone m) {
    if (m.hour == null || m.minute == null) return '';
    return ' · ${m.hour.toString().padLeft(2, '0')}:${m.minute.toString().padLeft(2, '0')}';
  }

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 84,
            child: Text(label,
                style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context)))),
          Expanded(child: Text(value,
              style: TextStyle(fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.inkOf(context)))),
        ]),
      );

  void _showMore(BuildContext context, DayEvent event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      builder: (sheetCtx) => SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 10),
          Container(width: 48, height: 5,
            decoration: BoxDecoration(color: AppColors.apricot,
                borderRadius: BorderRadius.circular(99))),
          const SizedBox(height: 14),
          const Text('更多操作',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                color: AppColors.inkSub)),
          const SizedBox(height: 8),
          _sheetItem(icon: Icons.image_outlined, label: '存图到相册',
            onTap: () async {
              // 先关闭弹窗，再显示结果提示，避免遮罩挡住 SnackBar
              if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
              final result = await ShareService.saveToGallery(_exportKey);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result),
                    duration: const Duration(seconds: 2)),
                );
              }
            }),
          _sheetItem(icon: Icons.push_pin_outlined,
            label: event.pinned ? '取消置顶' : '置顶',
            onTap: () async {
              await ref.read(repositoryProvider).pin(event.id, !event.pinned);
              // 置顶会影响组件排序，同步给原生组件
              try {
                await ref.read(widgetSyncProvider)(ref);
              } catch (_) {}
              if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
            }),
          _sheetItem(icon: Icons.delete_outline, label: '删除', danger: true,
            onTap: () {
              Navigator.of(sheetCtx).pop();
              _confirmDelete(context, event);
            }),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(sheetCtx).pop(),
                borderRadius: BorderRadius.circular(AppShadows.pill),
                child: Container(
                  height: 46, alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.cancelBg,
                    borderRadius: BorderRadius.circular(AppShadows.pill)),
                  child: const Text('取消',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                        color: AppColors.inkSub)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ]),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, DayEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.sheet,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShadows.cardRadius)),
        title: const Text('删除纪念日',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('确定要删除「${event.title}」吗？删除后无法恢复。',
            style: const TextStyle(fontSize: 13.5, color: AppColors.inkSub)),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('取消',
                style: TextStyle(color: AppColors.inkSub)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('删除',
                style: TextStyle(color: AppColors.danger,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(repositoryProvider).delete(event.id);
    try {
      await ref.read(widgetSyncProvider)(ref);
    } catch (_) {}
    if (!mounted) return;
    // ignore: use_build_context_synchronously
    _backToHome(context);
  }

  Widget _sheetItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final color = danger ? AppColors.danger : AppColors.orangeDark;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: danger ? Colors.transparent : AppColors.divider,
            ),
          ),
        ),
        child: Row(children: [
          SizedBox(width: 26, child: Icon(icon, size: 20, color: color)),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(fontSize: 14,
            fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }
}
