import 'package:flutter/material.dart';

/// VoltMood Design Tokens — Warm Coral, Studio Teal & Alabaster Cream.
/// Intentionally distinct from generic purple-blue AI gradients.
class AppTokens {
  AppTokens._();

  // Brand Palette — Light
  static const Color lightBg = Color(0xFFFAF7F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF2ECE1);
  static const Color lightPrimary = Color(0xFFC84427); // Deep coral-vermilion (>4.8:1 with white)
  static const Color lightPrimaryBright = Color(0xFFE85D3F); // Graphic/fill accent
  static const Color lightPrimaryContainer = Color(0xFFFFE5DD);
  static const Color lightSecondary = Color(0xFF0E7C7B); // Studio teal (>5.0:1 with white)
  static const Color lightSecondaryContainer = Color(0xFFD9F0EF);
  static const Color lightAmber = Color(0xFFD97706); // Pro / warmth accent
  static const Color lightAmberContainer = Color(0xFFFEF3C7);
  static const Color lightAmberText = Color(0xFF92400E);
  static const Color lightInk = Color(0xFF1A1715);
  static const Color lightMuted = Color(0xFF5F5850);
  static const Color lightOutline = Color(0xFFE4DDD2);

  // Brand Palette — Dark (first-class, not inverted)
  static const Color darkBg = Color(0xFF121417);
  static const Color darkSurface = Color(0xFF1B1E23);
  static const Color darkSurfaceVariant = Color(0xFF252A31);
  static const Color darkPrimary = Color(0xFFFF8364);
  static const Color darkOnPrimary = Color(0xFF2B0B03);
  static const Color darkPrimaryContainer = Color(0xFF4F1B0E);
  static const Color darkSecondary = Color(0xFF4FD1CE);
  static const Color darkOnSecondary = Color(0xFF052423);
  static const Color darkSecondaryContainer = Color(0xFF123837);
  static const Color darkAmber = Color(0xFFF5B041);
  static const Color darkAmberContainer = Color(0xFF3E2A06);
  static const Color darkInk = Color(0xFFF5F2EC);
  static const Color darkMuted = Color(0xFFB5AFA6);
  static const Color darkOutline = Color(0xFF2E343D);

  // Spacing rhythm (4 / 8 dp)
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;

  // Radii
  static const double rSmall = 10;
  static const double rCard = 16;
  static const double rSheet = 24;
  static const double rPill = 999;

  // Motion tokens
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration gentle = Duration(milliseconds: 420);
  static const Curve easeOut = Curves.easeOutCubic;
}

ThemeData buildVoltMoodTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = isDark
      ? const ColorScheme.dark(
          primary: AppTokens.darkPrimary,
          onPrimary: AppTokens.darkOnPrimary,
          primaryContainer: AppTokens.darkPrimaryContainer,
          onPrimaryContainer: Color(0xFFFFD8CE),
          secondary: AppTokens.darkSecondary,
          onSecondary: AppTokens.darkOnSecondary,
          secondaryContainer: AppTokens.darkSecondaryContainer,
          onSecondaryContainer: Color(0xFFCCF5F4),
          tertiary: AppTokens.darkAmber,
          onTertiary: Color(0xFF2B1B00),
          tertiaryContainer: AppTokens.darkAmberContainer,
          onTertiaryContainer: Color(0xFFFDE68A),
          surface: AppTokens.darkSurface,
          onSurface: AppTokens.darkInk,
          surfaceContainerHighest: AppTokens.darkSurfaceVariant,
          onSurfaceVariant: AppTokens.darkMuted,
          outline: AppTokens.darkOutline,
          outlineVariant: AppTokens.darkOutline,
          error: Color(0xFFFF6B6B),
          onError: Color(0xFF2A0505),
        )
      : const ColorScheme.light(
          primary: AppTokens.lightPrimary,
          onPrimary: Colors.white,
          primaryContainer: AppTokens.lightPrimaryContainer,
          onPrimaryContainer: Color(0xFF6B1D0C),
          secondary: AppTokens.lightSecondary,
          onSecondary: Colors.white,
          secondaryContainer: AppTokens.lightSecondaryContainer,
          onSecondaryContainer: Color(0xFF063B3A),
          tertiary: AppTokens.lightAmber,
          onTertiary: Colors.white,
          tertiaryContainer: AppTokens.lightAmberContainer,
          onTertiaryContainer: AppTokens.lightAmberText,
          surface: AppTokens.lightSurface,
          onSurface: AppTokens.lightInk,
          surfaceContainerHighest: AppTokens.lightSurfaceVariant,
          onSurfaceVariant: AppTokens.lightMuted,
          outline: AppTokens.lightOutline,
          outlineVariant: AppTokens.lightOutline,
          error: Color(0xFFB42318),
          onError: Colors.white,
        );

  final baseText = TextTheme(
    displaySmall: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w800,
      height: 1.15,
      letterSpacing: -0.6,
      color: scheme.onSurface,
    ),
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w800,
      height: 1.2,
      letterSpacing: -0.4,
      color: scheme.onSurface,
    ),
    headlineSmall: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.25,
      color: scheme.onSurface,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: scheme.onSurface,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: scheme.onSurface,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: scheme.onSurface,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.48,
      color: scheme.onSurface,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: scheme.onSurfaceVariant,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.35,
      color: scheme.onSurfaceVariant,
    ),
    labelLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: scheme.onSurface,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: scheme.onSurfaceVariant,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? AppTokens.darkBg : AppTokens.lightBg,
    textTheme: baseText,
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? AppTokens.darkBg : AppTokens.lightBg,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: baseText.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.rCard),
        side: BorderSide(color: scheme.outline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rPill)),
      side: BorderSide(color: scheme.outline),
      backgroundColor: scheme.surface,
      selectedColor: scheme.secondaryContainer,
      labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: scheme.onSurface),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.secondaryContainer,
      elevation: 0,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? scheme.secondary : scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: selected ? scheme.secondary : scheme.onSurfaceVariant,
        );
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: scheme.secondary,
      inactiveTrackColor: scheme.surfaceContainerHighest,
      thumbColor: scheme.secondary,
      overlayColor: scheme.secondary.withValues(alpha: 0.14),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return scheme.onSurfaceVariant;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return scheme.secondary;
        return scheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.transparent;
        return scheme.outline;
      }),
    ),
    dividerTheme: DividerThemeData(color: scheme.outline, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rSheet)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
