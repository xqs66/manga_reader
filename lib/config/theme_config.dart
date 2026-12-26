import 'package:flutter/material.dart';
import 'package:manga_reader/config/ui_config.dart';
import 'package:manga_reader/ui/widgets/app_icon.dart';

class ThemeConfig {
  static ThemeData light = _buildTheme(.light);

  static ThemeData dark = _buildTheme(.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final ink = isDark ? UiConfig.inkDark : UiConfig.ink;
    final mute = isDark ? UiConfig.muteDark : UiConfig.mute;
    final bg = isDark ? UiConfig.bgDark : UiConfig.bg;
    final line = isDark ? UiConfig.lineDark : UiConfig.line;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: UiConfig.primaryColor,
        brightness: brightness,
        primary: UiConfig.primaryColor,
        surface: bg,
        onSurface: ink,
      ),
      scaffoldBackgroundColor: bg,
      dividerColor: line,
      appBarTheme: AppBarTheme(
        surfaceTintColor: Colors.transparent,
        backgroundColor: bg,
        foregroundColor: ink,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: ink,
        ),
        iconTheme: IconThemeData(color: ink, size: 18),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const AppIcon(AppIcons.back),
        closeButtonIconBuilder: (_) => const AppIcon(AppIcons.close),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: bg,
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: bg,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: UiConfig.primaryColor,
            );
          }
          return TextStyle(fontSize: 11, color: mute);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: UiConfig.primaryColor, size: 22);
          }
          return IconThemeData(color: mute, size: 22);
        }),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(12),
          side: BorderSide(color: line),
        ),
        color: bg,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: bg,
        selectedColor: UiConfig.primaryColor,
        side: BorderSide(color: line),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: mute,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: .circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: UiConfig.primaryColor,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: UiConfig.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
