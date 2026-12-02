import 'package:flutter/material.dart';
import 'package:daymoment/core/theme/app_colors.dart';

/// 统一字号与字重，圆润柔和（思源黑体可变字重模拟圆体观感）。
abstract final class AppTextStyles {
  static TextStyle title(BuildContext context, {double scale = 1.0}) => TextStyle(
        fontFamily: 'NotoSansSC',
        fontVariations: const [FontVariation('wght', 650)],
        fontSize: 16 * scale,
        fontWeight: FontWeight.w600,
        color: AppColors.inkOf(context),
      );

  static TextStyle bigNumber({required Color color, double fontSize = 76}) =>
      TextStyle(
        fontFamily: 'NotoSansSC',
        fontVariations: const [FontVariation('wght', 700)],
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.03,
        height: 1.0,
        color: color,
      );

  static TextStyle label(BuildContext context, {double scale = 1.0}) =>
      TextStyle(
        fontFamily: 'NotoSansSC',
        fontSize: 11 * scale,
        color: AppColors.mutedOf(context),
      );

  static TextStyle body(BuildContext context, {double scale = 1.0}) => TextStyle(
        fontFamily: 'NotoSansSC',
        fontVariations: const [FontVariation('wght', 550)],
        fontSize: 15 * scale,
        fontWeight: FontWeight.w500,
        color: AppColors.inkOf(context),
      );
}
