import 'package:flutter/material.dart';

class AppColors {
  static const Color emeraldDark = Color(0xFF063729);
  static const Color emeraldPrimary = Color(0xFF0B533E);
  static const Color emeraldLight = Color(0xFF147A5C);
  static const Color goldPrimary = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF3E5AB);
  static const Color goldDark = Color(0xFFAA8418);
  static const Color creamWhite = Color(0xFFFAF8F2);
  static const Color darkBg = Color(0xFF041D16);
  static const Color darkSurface = Color(0xFF0A2E23);

  static const List<Color> tasbihPalette = [
    Color(0xFF0B533E),
    Color(0xFFD4AF37),
    Color(0xFF1E6B7B),
    Color(0xFF7B3F00),
    Color(0xFF4A2545),
    Color(0xFF2E5A44),
  ];
}

class AppTheme {
  static ThemeData buildTheme({
    required bool isDark,
    required Color accentColor,
  }) {
    final baseBg = isDark ? AppColors.darkBg : AppColors.creamWhite;
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final onSurface = isDark ? const Color(0xFFF5F3EC) : const Color(0xFF102A22);

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: isDark ? AppColors.goldPrimary : accentColor,
      onPrimary: isDark ? AppColors.darkBg : Colors.white,
      secondary: isDark ? AppColors.emeraldLight : AppColors.goldDark,
      onSecondary: Colors.white,
      error: const Color(0xFFC62828),
      onError: Colors.white,
      surface: surface,
      onSurface: onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: baseBg,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.emeraldDark : accentColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: isDark ? 2 : 3,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: AppColors.goldPrimary.withOpacity(isDark ? 0.25 : 0.35),
            width: 1,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.emeraldDark : Colors.white,
        indicatorColor: AppColors.goldPrimary.withOpacity(0.25),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected
                ? (isDark ? AppColors.goldLight : accentColor)
                : (isDark ? Colors.white70 : Colors.black54),
          );
        }),
      ),
    );
  }
}
