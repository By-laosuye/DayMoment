import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class OrangeHeader extends StatelessWidget {
  final String text;
  final bool plain;       // true = 白底黑字（次卡）
  final double fontSize;
  const OrangeHeader({
    super.key, required this.text, this.plain = false, this.fontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    const gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.headerTop, AppColors.headerBottom],
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
      decoration: BoxDecoration(
        gradient: plain ? null : gradient,
        color: plain
            ? (dark ? AppColors.paperDark : AppColors.paper)
            : null,
        border: plain
            ? Border(bottom: BorderSide(color: AppColors.dividerOf(context)))
            : null,
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: plain
              ? AppColors.inkOf(context)
              : AppColors.orangeInk,
        ),
      ),
    );
  }
}
