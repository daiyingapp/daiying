import 'package:material_ui/material_ui.dart';

/// 双主题色板：所有颜色从设计的 hybrid-light / hybrid-dark 稿中取。
/// 明亮 = 灰绿网格纸 + 米白票根；暗黑 = 暗房棕黑 + 暖橙光。
@immutable
class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.accent,
    required this.onAccent,
    required this.muted,
    required this.line,
  });

  /// 页面底色（浅灰绿 / 暗房棕黑）
  final Color background;

  /// 票根卡片纸面
  final Color surface;

  /// 主文字：墨黑 / 米白
  final Color ink;

  /// 强调色：信号橙
  final Color accent;

  /// 橙色上的文字颜色（深色）
  final Color onAccent;

  /// 次级文字
  final Color muted;

  /// 细分隔线
  final Color line;

  static const AppPalette light = AppPalette(
    background: Color(0xFFECEFE6),
    surface: Color(0xFFFBF5E8),
    ink: Color(0xFF141713),
    accent: Color(0xFFFF4D1C),
    onAccent: Color(0xFF1A1108),
    muted: Color(0xFF60685D),
    line: Color(0x380D100E),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF0B0907),
    surface: Color(0xFF17110D),
    ink: Color(0xFFF2EADB),
    accent: Color(0xFFFF6A2B),
    onAccent: Color(0xFF1A1008),
    muted: Color(0xFFA49684),
    line: Color(0x33F2EADB),
  );
}

extension AppPaletteContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  AppPalette get palette => isDarkMode ? AppPalette.dark : AppPalette.light;
}
