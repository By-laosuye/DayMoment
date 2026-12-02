import 'package:flutter/material.dart';

/// 奶油柔和轻拟物配色（与 ui_mock_v3/design.css 一一对应）。
/// token 名称保持兼容，仅替换色值为低饱和暖杏 + 浅奶橘。
abstract final class AppColors {
  // 背景与纸面
  static const wood = Color(0xFFFAF4EA);        // 浅米色主背景
  static const bgDeep = Color(0xFFF5EDDF);      // 浅米加深（分段控件底）
  static const paper = Color(0xFFFFFCF7);       // 奶白卡片
  static const paper2 = Color(0xFFFFF8EF);      // 奶白次层
  static const sheet = Color(0xFFFFFDF9);       // 底部弹窗

  // 暖杏 / 浅奶橘主色（低饱和、不刺眼）
  static const apricot = Color(0xFFF4DBC0);     // 暖杏
  static const cream = Color(0xFFF8CFAC);       // 浅奶橘
  static const orange = Color(0xFFE8955C);      // 主色（加深，提升对比）
  static const orangeLight = Color(0xFFF8CFAC); // 浅奶橘渐变起
  static const orangeDark = Color(0xFFC4702F);  // 深暖橘（强调文字，加深）
  static const orangeInk = Color(0xFF7A4526);   // 橘色上的深棕文字（加深）
  static const primarySoft = Color(0xFFFCE0C6); // 主色浅底（标签）

  static const headerTop = Color(0xFFF4B477);
  static const headerBottom = Color(0xFFE89B5A);

  // 文字（暖棕，加深以强化与背景的对比）
  static const ink = Color(0xFF2E251E);         // 主文字（近黑深棕）
  static const inkSub = Color(0xFF5B4A3C);      // 次级
  static const inkMuted = Color(0xFF8B7969);    // 辅助浅灰（加深）

  static const info = Color(0xFFFFF8EF);
  static const divider = Color(0xFFF1E8DB);
  static const dateBar = Color(0xFFF5EDDF);
  static const segmentBg = Color(0xFFF4ECDF);
  static const segmentInk = Color(0xFF8A5B39);   // 加深
  static const lunarBg = Color(0xFFFCE9D8);     // 农历/标签底色
  static const lunarInk = Color(0xFF9A5E33);    // 加深
  static const cancelBg = Color(0xFFF4ECDF);
  static const danger = Color(0xFFC2604F);      // 柔和红（删除，加深）

  // 深色模式（暖棕夜间，保持柔和）
  static const woodDark = Color(0xFF2C2621);
  static const paperDark = Color(0xFF3A322B);
  static const inkDark = Color(0xFFF4EBE1);
  static const inkMutedDark = Color(0xFFB7A99C);
  static const dividerDark = Color(0xFF4A4038);
  static const infoDark = Color(0xFF42392F);

  // 分类语义色（小面积使用）
  static const sage = Color(0xFF9DB09F);
  static const rose = Color(0xFFD3A2A2);
  static const amber = Color(0xFFE0B57E);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color paperOf(BuildContext context) =>
      isDark(context) ? paperDark : paper;
  static Color inkOf(BuildContext context) =>
      isDark(context) ? inkDark : ink;
  static Color mutedOf(BuildContext context) =>
      isDark(context) ? inkMutedDark : inkMuted;
  static Color subOf(BuildContext context) =>
      isDark(context) ? inkMutedDark : inkSub;
  static Color dividerOf(BuildContext context) =>
      isDark(context) ? dividerDark : divider;
  static Color infoOf(BuildContext context) =>
      isDark(context) ? infoDark : info;
  static Color lunarBgOf(BuildContext context) =>
      isDark(context) ? infoDark : lunarBg;
}

/// 统一的软弥散浅阴影（暖色、低透明度、不厚重）。
abstract final class AppShadows {
  static const Color tint = Color(0x22C0997A);
  static const List<BoxShadow> soft = [
    BoxShadow(color: tint, blurRadius: 26, spreadRadius: 0, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x12C0997A), blurRadius: 8, offset: Offset(0, 3)),
  ];
  static const List<BoxShadow> small = [
    BoxShadow(color: tint, blurRadius: 14, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> fab = [
    BoxShadow(color: Color(0x4ADE9968), blurRadius: 22, offset: Offset(0, 10)),
  ];

  /// 超大圆角（轻拟物）
  static const double cardRadius = 28;
  static const double innerRadius = 20;
  static const double pill = 999;
}
