import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/day_event.dart';
import '../../providers/settings_providers.dart';
import 'big_number.dart';

/// 纪念日卡片：card=大图卡片模式，list=简洁列表模式。
class DayCard extends ConsumerWidget {
  final DayEvent event;
  final bool listMode;
  final bool primary;
  final VoidCallback onTap;

  const DayCard({
    super.key,
    required this.event,
    required this.onTap,
    this.listMode = false,
    this.primary = false,
  });

  /// 柔和封面渐变（按 id 轮换，营造卡片背景感）
  List<Color> get _cover => switch (event.id % 3) {
        0 => [AppColors.cream, AppColors.apricot],
        1 => [AppColors.apricot, const Color(0xFFF1C7AC)],
        _ => [const Color(0xFFF7E4D2), AppColors.cream],
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showLunar = ref.watch(showLunarProvider);
    return listMode
        ? _listCard(context, showLunar)
        : _bigCard(context, showLunar);
  }

  Widget _bigCard(BuildContext context, bool showLunar) {
    final bg = event.bgImagePath;
    final days = displayDays(event);
    final isCountdown = event.type == EventType.countdown;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.paperOf(context),
        borderRadius: BorderRadius.circular(AppShadows.cardRadius),
        boxShadow: AppShadows.soft,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppShadows.cardRadius),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                if (bg != null && bg.isNotEmpty)
                  Positioned.fill(child: Opacity(
                    opacity: 0.45,
                    child: Image.file(io.File(bg), fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox()),
                  )),
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // 柔和封面条
                  Container(
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: _cover),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    alignment: Alignment.centerLeft,
                    child: Text(event.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontVariations: [FontVariation('wght', 650)],
                          color: AppColors.orangeInk)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    child: Column(children: [
                      isCountdown && days == 0
                          ? Text('就是今天',
                              style: TextStyle(fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkOf(context)))
                          : BigNumber(
                              value: days,
                              fontSize: 76,
                              color: AppColors.inkOf(context)),
                      const SizedBox(height: 4),
                      Text(isCountdown ? '天后' : '天',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mutedOf(context))),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(AppShadows.pill),
                        ),
                        child: Text(eventDateTextCompact(event, showLunar: showLunar),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.orangeDark)),
                      ),
                    ]),
                  ),
                ]),
                if (event.pinned)
                  Positioned(
                    top: 12,
                    right: 14,
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(220),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.push_pin_rounded,
                          size: 20, color: AppColors.orangeDark),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _listCard(BuildContext context, bool showLunar) {
    final days = displayDays(event);
    final bg = event.bgImagePath;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.paperOf(context),
        borderRadius: BorderRadius.circular(AppShadows.cardRadius),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppShadows.cardRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Stack(
              children: [
                Row(children: [
                  // 柔和缩略块
                  Container(
                    width: 58, height: 58,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: _cover),
                      borderRadius: BorderRadius.circular(18),
                      image: bg != null && bg.isNotEmpty
                          ? DecorationImage(
                              image: FileImage(io.File(bg)), fit: BoxFit.cover)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text('$days',
                        style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        if (event.pinned) ...[
                          const Icon(Icons.push_pin_rounded,
                              size: 13, color: AppColors.orangeDark),
                          const SizedBox(width: 4),
                        ],
                        Flexible(child: Text(event.title,
                          style: TextStyle(fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context)),
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ]),
                      const SizedBox(height: 5),
                      Text(eventDateTextCompact(event, showLunar: showLunar),
                          style: TextStyle(fontSize: 11,
                            color: AppColors.mutedOf(context))),
                    ],
                  )),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('$days',
                        style: const TextStyle(fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.orangeDark)),
                    Text('天', style: TextStyle(fontSize: 11,
                        color: AppColors.mutedOf(context))),
                  ]),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
