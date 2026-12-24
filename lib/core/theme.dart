import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const green = Color(0xFF14523D);
  static const deepGreen = Color(0xFF0B3327);
  static const logoBlack = Color(0xFF050506);
  static const cream = Color(0xFFFAF5E9);
  static const gold = Color(0xFFC6A45C);

  /// Gold that stays readable as text on green.
  static const lightGold = Color(0xFFF3DBA0);
  static const night = Color(0xFF0D1713);
}

const _cardRadius = BorderRadius.all(Radius.circular(24));
const _controlRadius = BorderRadius.all(Radius.circular(16));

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
          onSurfaceVariant: const Color(0xFFB9C2BA),
          surfaceContainer: const Color(0xFF1B2B24),
          surfaceContainerLow: const Color(0xFF14211B),
          outlineVariant: const Color(0xFF2B3D35),
        )
      : base.copyWith(
          primary: AppColors.green,
          onPrimary: Colors.white,
          secondary: const Color(0xFF7A5C17),
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFF3E7C8),
          onSecondaryContainer: const Color(0xFF2F2408),
          surface: const Color(0xFFF8F3E7),
          onSurface: const Color(0xFF1C2622),
          onSurfaceVariant: const Color(0xFF56605A),
          surfaceContainer: const Color(0xFFF1EBDC),
          surfaceContainerLow: const Color(0xFFFFFDF8),
          outlineVariant: const Color(0xFFE6DDC8),
        );
  const buttonText = TextStyle(
    fontFamily: 'NotoSansMalayalam',
    fontWeight: FontWeight.bold,
    fontSize: 15,
  );
  const buttonShape = RoundedRectangleBorder(borderRadius: _controlRadius);
  OutlineInputBorder field(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: _controlRadius,
        borderSide: BorderSide(color: color, width: width),
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: 'NotoSansMalayalam',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.green,
      foregroundColor: AppColors.cream,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 68,
      titleTextStyle: TextStyle(
        fontFamily: 'NotoSansMalayalam',
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: AppColors.cream,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: dark ? 0 : 2,
      shadowColor: AppColors.green.withValues(alpha: 0.18),
      surfaceTintColor: Colors.transparent,
      color: scheme.surfaceContainerLow,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: _cardRadius,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.primary,
      titleTextStyle: TextStyle(
        fontFamily: 'NotoSansMalayalam',
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: scheme.onSurface,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: 'NotoSansMalayalam',
        fontSize: 13.5,
        color: scheme.onSurfaceVariant,
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        shape: const WidgetStatePropertyAll(buttonShape),
        side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainer,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurface,
        ),
        iconColor: WidgetStatePropertyAll(scheme.onPrimary),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: field(scheme.outlineVariant),
      enabledBorder: field(scheme.outlineVariant),
      focusedBorder: field(scheme.primary, 2),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainer,
      linearMinHeight: 6,
      borderRadius: BorderRadius.circular(6),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
      titleTextStyle: TextStyle(
        fontFamily: 'NotoSansMalayalam',
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: scheme.primary,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.deepGreen,
      contentTextStyle: TextStyle(
        fontFamily: 'NotoSansMalayalam',
        color: AppColors.cream,
      ),
      actionTextColor: AppColors.lightGold,
      shape: buttonShape,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: scheme.primary,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.primary,
      selectedIconTheme: IconThemeData(color: scheme.onPrimary),
      unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      selectedLabelTextStyle: TextStyle(
        fontFamily: 'NotoSansMalayalam',
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: scheme.primary,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontFamily: 'NotoSansMalayalam',
        fontSize: 15,
        color: scheme.onSurface,
      ),
    ),
  );
}
