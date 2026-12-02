import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData build(Brightness brightness, {double fontScale = 1.0}) {
    final dark = brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'NotoSansSC',
      scaffoldBackgroundColor: dark ? AppColors.woodDark : AppColors.wood,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.orange,
        brightness: brightness,
        surface: dark ? AppColors.paperDark : AppColors.paper,
      ),
    );
    return base.copyWith(
      cardTheme: CardTheme(
        color: dark ? AppColors.paperDark : AppColors.paper,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShadows.cardRadius)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'NotoSansSC',
          fontSize: 17 * fontScale,
          fontWeight: FontWeight.w700,
          color: dark ? AppColors.inkDark : AppColors.ink,
        ),
        iconTheme: IconThemeData(color: dark ? AppColors.inkDark : AppColors.ink),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? AppColors.paperDark : AppColors.sheet,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: dark ? AppColors.paperDark : AppColors.sheet,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(36)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: dark ? AppColors.dividerDark : AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'NotoSansSC',
        bodyColor: dark ? AppColors.inkDark : AppColors.ink,
        displayColor: dark ? AppColors.inkDark : AppColors.ink,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.orange,
        thumbColor: AppColors.orange,
        inactiveTrackColor: AppColors.divider,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (_) => dark ? AppColors.paperDark : Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppColors.orange : null),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: dark ? AppColors.paperDark : AppColors.sheet,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShadows.cardRadius)),
      ),
    );
  }
}
