import 'package:flutter/material.dart';

/// 计时数字：直接进入最终值，不播放 0→N 跳动动画，避免进入详情页时数字闪烁。
class BigNumber extends StatelessWidget {
  final int value;
  final double fontSize;
  final Color color;

  const BigNumber({
    super.key,
    required this.value,
    this.fontSize = 76,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '$value',
        style: TextStyle(
          fontFamily: 'NotoSansSC',
          fontVariations: const [FontVariation('wght', 700)],
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.03,
          height: 1.0,
          color: color,
        ),
      ),
    );
  }
}
