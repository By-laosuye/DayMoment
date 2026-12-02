import 'dart:math' show min;
import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/day_event.dart';
import 'wood_background.dart';

/// DaysMatter 风格导出卡片：竖纹木纹底 + 橙色缝线标题条 + 网格纸数字区。
/// 固定尺寸离屏渲染，用于分享与存图，对应设计稿 06_export_card.html。
class ExportCard extends StatelessWidget {
  final DayEvent event;
  const ExportCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final isCountdown = event.type == EventType.countdown;
    final days = displayDays(event);
    final headline = isCountdown ? '距离${event.title}还有' : '${event.title} · 第';
    final d = event.targetDate;
    final dateLine = '${isCountdown ? '目标日' : '起始日'}: '
        '${d.year}-${d.month}-${d.day} 星期${weekdayCn(d.weekday)}';

    return Container(
      width: 360,
      height: 410,
      color: const Color(0xFFD9B98F),
      child: Stack(children: [
        // 竖纹木纹底（与 App 背景同源）
        Positioned.fill(child: WoodGrainPainter.widget(dark: false)),
        // 主内容
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 29),
          child: Column(children: [
            const SizedBox(height: 15),
            const Text(
              'DayMoment',
              style: TextStyle(
                fontFamily: 'NotoSansSC',
                fontSize: 23,
                color: Color(0xFF9C7548),
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 302,
              decoration: BoxDecoration(
                color: const Color(0xFFFCFCFA),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x734A280E),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                  BoxShadow(
                    color: const Color(0x384A280E),
                    blurRadius: 9,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(children: [
                // 橙色标题条（带白色虚线缝线）
                Container(
                  height: 50,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFF9F2E), Color(0xFFF2791A)],
                    ),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(7),
                          child: CustomPaint(painter: _StitchPainter()),
                        ),
                      ),
                      Text(
                        headline,
                        style: const TextStyle(
                          fontFamily: 'NotoSansSC',
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontVariations: [FontVariation('wght', 650)],
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                // 数字区（网格纸）
                Container(
                  height: 190,
                  color: const Color(0xFFFCFCFA),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(child: CustomPaint(painter: _GridPainter())),
                      Text(
                        '$days',
                        style: const TextStyle(
                          fontFamily: 'NotoSansSC',
                          fontSize: 125,
                          color: Color(0xFF262322),
                          fontWeight: FontWeight.w800,
                          fontVariations: [FontVariation('wght', 800)],
                          letterSpacing: -5,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                // 起始日条
                Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F6F4),
                    border: Border(top: BorderSide(color: Color(0xFFEDEDEA), width: 1)),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)),
                  ),
                  child: Text(
                    dateLine,
                    style: const TextStyle(
                      fontFamily: 'NotoSansSC',
                      fontSize: 13.5,
                      color: Color(0xFF8E8E8E),
                      fontVariations: [FontVariation('wght', 500)],
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ]),
            ),
          ]),
        ),
        // 底部水印
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 28,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x404A280E),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(children: [
                Container(
                  height: 10,
                  color: const Color(0xFF4A9BE0),
                  alignment: Alignment.center,
                  child: const Text(
                    '倒数日',
                    style: TextStyle(
                      fontFamily: 'NotoSansSC',
                      fontSize: 7.5,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$days',
                      style: const TextStyle(
                        fontFamily: 'NotoSansSC',
                        fontSize: 14,
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(width: 8),
            const Text(
              '倒数日 · DayMoment',
              style: TextStyle(
                fontFamily: 'NotoSansSC',
                fontSize: 15.5,
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontVariations: [FontVariation('wght', 650)],
                letterSpacing: 1,
                shadows: [
                  Shadow(
                    color: Color(0x664A280E),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// 网格纸背景（横向 + 纵向细线）
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x1A788C96)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 13) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += 13) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 橙色标题条内的白色虚线缝线
class _StitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const dash = 5.0;
    const gap = 3.0;
    final paint = Paint()
      ..color = const Color(0xBFFFFFFF)
      ..strokeWidth = 1.5;
    final r = Rect.fromLTWH(0, 0, size.width, size.height);
    for (double x = r.left; x < r.right; x += dash + gap) {
      canvas.drawLine(
        Offset(x, r.top),
        Offset(min(x + dash, r.right), r.top),
        paint,
      );
      canvas.drawLine(
        Offset(x, r.bottom),
        Offset(min(x + dash, r.right), r.bottom),
        paint,
      );
    }
    for (double y = r.top; y < r.bottom; y += dash + gap) {
      canvas.drawLine(
        Offset(r.left, y),
        Offset(r.left, min(y + dash, r.bottom)),
        paint,
      );
      canvas.drawLine(
        Offset(r.right, y),
        Offset(r.right, min(y + dash, r.bottom)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
