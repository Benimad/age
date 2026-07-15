import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Smart Age design system.
///
/// Brand: indigo -> violet gradient, soft neutral surfaces, true-dark mode.
/// Type: Plus Jakarta Sans (display / titles) + Inter (body / labels).
class AppTheme {
  // ── Brand palette ─────────────────────────────────────────────
  static const Color primaryColor = Color(0xFF6366F1); // Indigo 500
  static const Color primaryDeep = Color(0xFF4F46E5); // Indigo 600
  static const Color secondaryColor = Color(0xFF8B5CF6); // Violet 500
  static const Color tertiaryColor = Color(0xFFEC4899); // Pink 500

  // Semantic
  static const Color successColor = Color(0xFF10B981); // Emerald 500
  static const Color warningColor = Color(0xFFF59E0B); // Amber 500
  static const Color errorColor = Color(0xFFF43F5E); // Rose 500
  static const Color infoColor = Color(0xFF0EA5E9); // Sky 500
  static const Color tealColor = Color(0xFF14B8A6); // Teal 500
  static const Color orangeColor = Color(0xFFF97316); // Orange 500

  // Light surfaces
  static const Color backgroundLight = Color(0xFFF6F7FB);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceAltLight = Color(0xFFF1F2F9);
  static const Color textLight = Color(0xFF171A2B);
  static const Color textMutedLight = Color(0xFF697088);
  static const Color outlineLight = Color(0xFFE6E8F2);

  // Dark surfaces
  static const Color backgroundDark = Color(0xFF0B0E1A);
  static const Color surfaceDark = Color(0xFF141828);
  static const Color surfaceAltDark = Color(0xFF1D2237);
  static const Color textDark = Color(0xFFEEF0FA);
  static const Color textMutedDark = Color(0xFF8E96B3);
  static const Color outlineDark = Color(0xFF272D45);

  // ── Gradients ─────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryColor, secondaryColor],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFA855F7)],
  );

  static LinearGradient tintGradient(Color color) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, Color.lerp(color, Colors.black, 0.18)!],
      );

  // ── Radii ─────────────────────────────────────────────────────
  static const double radiusSmall = 14.0;
  static const double radiusMedium = 18.0;
  static const double radiusLarge = 24.0;
  static const double radiusXLarge = 30.0;

  // ── Spacing (8px grid) ────────────────────────────────────────
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacingXxl = 48.0;

  // ── Shadows ───────────────────────────────────────────────────
  static List<BoxShadow> softShadow(Brightness brightness) => [
        BoxShadow(
          color: brightness == Brightness.light
              ? const Color(0xFF171A2B).withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.35),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> glowShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.35),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];

  // ── Typography ────────────────────────────────────────────────
  static TextStyle display({
    double fontSize = 32,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double? height,
    double letterSpacing = -0.5,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextTheme _textTheme(Color text, Color muted) {
    TextStyle jakarta(double size, FontWeight weight,
            {double spacing = 0, Color? color}) =>
        GoogleFonts.plusJakartaSans(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: spacing,
          color: color ?? text,
        );
    TextStyle inter(double size, FontWeight weight,
            {double spacing = 0, Color? color}) =>
        GoogleFonts.inter(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: spacing,
          color: color ?? text,
        );

    return TextTheme(
      displayLarge: jakarta(56, FontWeight.w800, spacing: -1.5),
      displayMedium: jakarta(44, FontWeight.w800, spacing: -1),
      displaySmall: jakarta(36, FontWeight.w800, spacing: -0.5),
      headlineLarge: jakarta(32, FontWeight.w800, spacing: -0.5),
      headlineMedium: jakarta(28, FontWeight.w700, spacing: -0.25),
      headlineSmall: jakarta(24, FontWeight.w700),
      titleLarge: jakarta(20, FontWeight.w700),
      titleMedium: jakarta(16, FontWeight.w700),
      titleSmall: jakarta(14, FontWeight.w600),
      bodyLarge: inter(16, FontWeight.w400, spacing: 0.1),
      bodyMedium: inter(14, FontWeight.w400),
      bodySmall: inter(12, FontWeight.w400, color: muted),
      labelLarge: inter(14, FontWeight.w600, spacing: 0.1),
      labelMedium: inter(12, FontWeight.w600, spacing: 0.3),
      labelSmall: inter(11, FontWeight.w600, spacing: 0.4),
    );
  }

  // ── Themes ────────────────────────────────────────────────────
  static ThemeData get lightTheme => _buildTheme(Brightness.light);
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final surface = isLight ? surfaceLight : surfaceDark;
    final surfaceAlt = isLight ? surfaceAltLight : surfaceAltDark;
    final background = isLight ? backgroundLight : backgroundDark;
    final text = isLight ? textLight : textDark;
    final muted = isLight ? textMutedLight : textMutedDark;
    final outline = isLight ? outlineLight : outlineDark;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer:
          isLight ? const Color(0xFFE7E8FF) : const Color(0xFF2B2F63),
      onPrimaryContainer: isLight ? primaryDeep : const Color(0xFFC7CAFF),
      secondary: secondaryColor,
      onSecondary: Colors.white,
      secondaryContainer:
          isLight ? const Color(0xFFF1E9FF) : const Color(0xFF3A2C63),
      onSecondaryContainer:
          isLight ? const Color(0xFF6D28D9) : const Color(0xFFDCC9FF),
      tertiary: tertiaryColor,
      onTertiary: Colors.white,
      error: errorColor,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      surfaceContainerHighest: surfaceAlt,
      surfaceContainerHigh: surfaceAlt,
      surfaceContainerLow: background,
      outline: outline,
      outlineVariant: isLight ? const Color(0xFFF0F1F8) : const Color(0xFF1C2138),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: isLight ? const Color(0xFF23273B) : const Color(0xFFEEF0FA),
      onInverseSurface: isLight ? Colors.white : const Color(0xFF171A2B),
      inversePrimary: const Color(0xFFB9BCFF),
    );

    final textTheme = _textTheme(text, muted);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,

      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: background,
        foregroundColor: text,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: text,
          letterSpacing: -0.25,
        ),
        systemOverlayStyle: isLight
            ? SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: surface,
                systemNavigationBarIconBrightness: Brightness.dark,
              )
            : SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: surface,
                systemNavigationBarIconBrightness: Brightness.light,
              ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
        ),
        margin: EdgeInsets.zero,
      ),

      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryColor.withValues(alpha: isLight ? 0.12 : 0.22),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? (isLight ? primaryDeep : const Color(0xFFB9BCFF)) : muted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.inter(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? (isLight ? primaryDeep : const Color(0xFFB9BCFF)) : muted,
          );
        }),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primaryColor, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: errorColor, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: errorColor, width: 1.8),
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          color: muted,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: muted.withValues(alpha: 0.7),
        ),
        prefixIconColor: muted,
        suffixIconColor: muted,
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: primaryColor.withValues(alpha: 0.4),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          minimumSize: const Size(64, 54),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 54),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isLight ? primaryDeep : const Color(0xFFB9BCFF),
          side: BorderSide(color: outline, width: 1.4),
          minimumSize: const Size(64, 54),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isLight ? primaryDeep : const Color(0xFFB9BCFF),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
        ),
        extendedSizeConstraints: const BoxConstraints.tightFor(height: 56),
        extendedTextStyle: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isLight ? const Color(0xFF23273B) : surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
        ),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        actionTextColor: const Color(0xFFB9BCFF),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: surfaceAlt,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: isLight ? const Color(0xFFEFF0F7) : const Color(0xFF20263E),
        thickness: 1,
        space: 1,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXLarge),
        ),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: text,
        ),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 14.5,
          color: muted,
          height: 1.5,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(radiusXLarge)),
        ),
        showDragHandle: true,
        dragHandleColor: outline,
        elevation: 0,
      ),

      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return isLight ? Colors.white : muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return isLight ? const Color(0xFFDFE1EE) : surfaceAlt;
        }),
      ),

      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: outline, width: 1.6),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return null;
        }),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: primaryColor.withValues(alpha: 0.15),
        thumbColor: Colors.white,
        overlayColor: primaryColor.withValues(alpha: 0.12),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: isLight ? const Color(0xFFE6E8F2) : surfaceAlt,
        circularTrackColor: isLight ? const Color(0xFFE6E8F2) : surfaceAlt,
      ),

      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: primaryColor,
        headerForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXLarge),
        ),
        dayShape: WidgetStateProperty.all(const CircleBorder()),
        todayBackgroundColor:
            WidgetStateProperty.all(primaryColor.withValues(alpha: 0.12)),
        todayForegroundColor: WidgetStateProperty.all(
            isLight ? primaryDeep : const Color(0xFFB9BCFF)),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return null;
        }),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return null;
        }),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: muted,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        subtitleTextStyle: GoogleFonts.inter(
          fontSize: 12.5,
          color: muted,
        ),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isLight ? const Color(0xFF23273B) : surfaceAlt,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: GoogleFonts.inter(fontSize: 12, color: Colors.white),
      ),
    );
  }
}
