import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const green = Color(0xFF14523D);
  static const logoBlack = Color(0xFF050506);
  static const cream = Color(0xFFFAF5E9);
  static const gold = Color(0xFFC6A45C);
  static const night = Color(0xFF0D1713);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: brightness,
  );
  final scheme = dark
      ? base.copyWith(
          primary: const Color(0xFF8FCDB2),
          onPrimary: const Color(0xFF06291D),
          secondary: const Color(0xFFDCC185),
          onSecondary: const Color(0xFF3A2C08),
          secondaryContainer: const Color(0xFF27483B),
          onSecondaryContainer: const Color(0xFFE8F3EC),
          surface: AppColors.night,
          onSurface: const Color(0xFFECE8DC),
          surfaceContainer: const Color(0xFF15231D),
          surfaceContainerLow: const Color(0xFF13201A),
        )
      : base.copyWith(
          primary: AppColors.green,
          onPrimary: Colors.white,
          secondary: const Color(0xFF7A5C17),
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFEBDDB8),
          onSecondaryContainer: const Color(0xFF2F2408),
          surface: AppColors.cream,
          onSurface: const Color(0xFF1C2622),
          surfaceContainer: const Color(0xFFF3ECDA),
          surfaceContainerLow: const Color(0xFFFFFCF4),
        );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: 'NotoSansMalayalam',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.green,
      foregroundColor: AppColors.cream,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
    ),
  );
}
