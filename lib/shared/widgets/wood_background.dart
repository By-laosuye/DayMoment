import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../data/settings/settings_store.dart';
import '../../providers/settings_providers.dart';

/// 全局页面背景：默认暖木纹肌理（DaysMatter 风格），可在设置中切换纯色。
/// 使用 CustomPainter 直接绘制，无需图片资源，减小安装包体积。
class WoodBackground extends ConsumerWidget {
  final Widget child;
  const WoodBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = AppColors.isDark(context);
    final style = ref.watch(bgStyleProvider);
    final solidColor = SettingsStore.bgColors[style];
    return Stack(
      children: [
        Positioned.fill(
          child: solidColor != null
              ? ColoredBox(color: Color(solidColor))
              : WoodGrainPainter.widget(dark: dark),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// 可复用的暖木纹绘制器（App 背景与导出卡片共用）。
class WoodGrainPainter extends CustomPainter {
  final bool dark;
  const WoodGrainPainter({this.dark = false});

  static Widget widget({bool dark = false}) =>
      CustomPaint(painter: WoodGrainPainter(dark: dark));

  @override
  void paint(Canvas canvas, Size size) {
    // 底色：暖木色渐变
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? [const Color(0xFF2C2621), const Color(0xFF251F1B)]
            : [const Color(0xFFE9C79A), const Color(0xFFD9AF7B)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    // 竖直木纹：细密纹理 + 深浅变化（正弦叠加，避免机械等距）
    for (double x = 0; x < size.width; x += 4) {
      final wave = sin(x * 0.085) * 0.5 + sin(x * 0.023) * 0.5;
      final alpha = dark
            ? (0.02 + (wave + 1) * 0.012) * 255
            : (0.06 + (wave + 1) * 0.075) * 255;
      final stripe = Paint()
        ..color = dark
            ? Color.fromARGB(alpha.toInt().clamp(0, 255), 255, 245, 230)
            : Color.fromARGB(alpha.toInt().clamp(0, 255), 120, 78, 40);
      canvas.drawRect(Rect.fromLTWH(x, 0, 1.3, size.height), stripe);
    }

    // 更深的木纹束（每约 46px 一道）
    for (double x = 12; x < size.width; x += 46) {
      final deep = Paint()
        ..color = dark
            ? const Color(0x14FFFFFF)
            : const Color(0x458A5A30);
      canvas.drawRect(Rect.fromLTWH(x, 0, 2.2, size.height), deep);
    }

    // 木板横向接缝（暗线 + 下方高光）
    const seamGap = 470.0;
    for (double y = seamGap; y < size.height; y += seamGap) {
      final seam = Paint()
        ..color = dark ? const Color(0x30FFFFFF) : const Color(0x5A8A5A30);
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2), seam);
      final hi = Paint()
        ..color = dark ? const Color(0x10FFFFFF) : const Color(0x40FFF6E6);
      canvas.drawRect(Rect.fromLTWH(0, y + 2, size.width, 1.5), hi);
    }

    // 柔光
    if (!dark) {
      _glow(canvas, const Offset(0, 0), 260, const Color(0x18FFF3E0));
      _glow(canvas, Offset(size.width, size.height), 240, const Color(0x14E8A96A));
    }
  }

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant WoodGrainPainter oldDelegate) =>
      oldDelegate.dark != dark;
}
