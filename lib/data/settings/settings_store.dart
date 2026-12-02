import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  static const _themeMode = 'theme_mode';      // system/light/dark
  static const _template = 'template';
  static const _showLunar = 'show_lunar';
  static const _notify = 'notify';
  static const _dateFormat = 'date_format';
  static const _fontScale = 'font_scale';
  static const _bgEnabled = 'bg_enabled';
  static const _fontBold = 'font_bold';
  static const _roundCorner = 'round_corner';
  static const _cornerRadius = 'corner_radius';
  static const _shadow = 'shadow';
  static const _homeView = 'home_view';    // card / list
  static const _bgStyle = 'bg_style';      // wood / 纯色 key

  /// 可选背景配色（key -> 名称, 主色, 深色）
  static const Map<String, String> bgStyles = {
    'wood': '原木纹',
    'cream': '奶油白',
    'sakura': '樱花粉',
    'mint': '薄荷绿',
    'sky': '雾霾蓝',
    'lilac': '香芋紫',
    'sand': '暖沙色',
  };

  /// 纯色背景色值（ARGB），wood 由绘制器处理
  static const Map<String, int> bgColors = {
    'cream': 0xFFF7F0E4,
    'sakura': 0xFFF7E6E6,
    'mint': 0xFFE4F0E8,
    'sky': 0xFFE3EDF6,
    'lilac': 0xFFEEE7F5,
    'sand': 0xFFF2E6D4,
  };

  final SharedPreferences _sp;
  SettingsStore(this._sp);

  String get themeMode => _sp.getString(_themeMode) ?? 'system';
  Future<void> setThemeMode(String v) => _sp.setString(_themeMode, v);

  String get template => _sp.getString(_template) ?? 'classic';
  Future<void> setTemplate(String v) => _sp.setString(_template, v);

  bool get showLunar => _sp.getBool(_showLunar) ?? true;
  Future<void> setShowLunar(bool v) => _sp.setBool(_showLunar, v);

  bool get notify => _sp.getBool(_notify) ?? true;
  Future<void> setNotify(bool v) => _sp.setBool(_notify, v);

  String get dateFormat => _sp.getString(_dateFormat) ?? 'YYYY-MM-DD';
  Future<void> setDateFormat(String v) => _sp.setString(_dateFormat, v);

  double get fontScale => _sp.getDouble(_fontScale) ?? 1.0;
  Future<void> setFontScale(double v) => _sp.setDouble(_fontScale, v);

  bool get bgEnabled => _sp.getBool(_bgEnabled) ?? true;
  Future<void> setBgEnabled(bool v) => _sp.setBool(_bgEnabled, v);

  bool get fontBold => _sp.getBool(_fontBold) ?? false;
  Future<void> setFontBold(bool v) => _sp.setBool(_fontBold, v);

  bool get roundCorner => _sp.getBool(_roundCorner) ?? true;
  Future<void> setRoundCorner(bool v) => _sp.setBool(_roundCorner, v);

  double get cornerRadius => _sp.getDouble(_cornerRadius) ?? 22;
  Future<void> setCornerRadius(double v) => _sp.setDouble(_cornerRadius, v);

  double get shadow => _sp.getDouble(_shadow) ?? 0.10;
  Future<void> setShadow(double v) => _sp.setDouble(_shadow, v);

  /// 首页视图：true=大图卡片，false=简洁列表
  bool get homeCardView => _sp.getBool(_homeView) ?? true;
  Future<void> setHomeCardView(bool v) => _sp.setBool(_homeView, v);

  /// 背景风格：默认 wood（木纹），其余为纯色 key
  String get bgStyle => _sp.getString(_bgStyle) ?? 'wood';
  Future<void> setBgStyle(String v) => _sp.setString(_bgStyle, v);
}
