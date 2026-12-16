import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// 把设计稿里的双主题落成 Material 3 ThemeData。
/// Material 只做可访问性底座；真正的颜色、字型、边框都由 AppPalette 控制。
abstract final class AppTheme {
  static const List<String> _serifFallback = [
    'Noto Serif CJK SC',
    'Songti SC',
    'STSong',
    'SimSun',
  ];

  static ThemeData light() => _build(AppPalette.light, Brightness.light);

  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
    ).copyWith(
      primary: palette.accent,
      onPrimary: palette.onAccent,
      secondary: palette.accent,
      onSecondary: palette.onAccent,
      surface: palette.surface,
      onSurface: palette.ink,
      onSurfaceVariant: palette.muted,
      outline: palette.line,
      outlineVariant: palette.line,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
    );

    final text = base.textTheme.apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
    );

    return base.copyWith(
      iconTheme: IconThemeData(color: palette.ink),
      textTheme: text.copyWith(
        displaySmall: TextStyle(
          fontFamily: 'serif',
          fontFamilyFallback: _serifFallback,
          fontSize: 48,
          height: 1.0,
          fontWeight: FontWeight.w900,
          letterSpacing: 4,
          color: palette.ink,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'serif',
          fontFamilyFallback: _serifFallback,
          fontSize: 34,
          height: 1.15,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: palette.ink,
        ),
        titleLarge: TextStyle(
          fontFamily: 'serif',
          fontFamilyFallback: _serifFallback,
          fontSize: 24,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: palette.ink,
        ),
        titleMedium: text.titleMedium?.copyWith(
          fontSize: 16,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: palette.ink,
        ),
        bodyMedium: text.bodyMedium?.copyWith(
          fontSize: 13,
          height: 1.7,
          color: palette.ink,
        ),
        bodySmall: text.bodySmall?.copyWith(
          fontSize: 11,
          height: 1.5,
          color: palette.muted,
        ),
        labelSmall: text.labelSmall?.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: palette.muted,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.line,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        hintStyle: TextStyle(color: palette.muted, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.accent, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.ink,
          foregroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
          minimumSize: const Size.fromHeight(48),
        ),
      ),
    );
  }
}
