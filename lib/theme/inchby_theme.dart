import 'package:material_ui/material_ui.dart';

/// Phase 2 Design Tokens — Exact mandatory Dark-Lime theme palette for Inchby.
/// Live-edit any color, radius, or spacing token here to restyle the entire app.
abstract final class InchbyColors {
  // Core canvas & outer laptop frame backdrop
  static const Color backdrop = Color(0xFF020302);
  static const Color background = Color(0xFF050706);
  static const Color ambientGlow = Color(0xFF101A10);

  // Card surfaces & subtle hairline borders
  static const Color cardStart = Color(0xFF0E1410);
  static const Color cardEnd = Color(0xFF151F16);
  static const Color surfaceElevated = Color(0xFF182219);
  static const Color accent = Color(0xFFB7FF00);
  static const Color accentInk = Color(0xFF101800);

  // Typography
  static const Color textPrimary = Color(0xFFF4F7F2);
  static const Color textSecondary = Color(0xFFA4AEA5);
  static const Color textMuted = Color(0xFF6F7A71);

  // Calm semantic tints (never harsh red streak-break banners)
  static const Color warmthAmber = Color(0xFFE7D08A);
  static const Color calmTeal = Color(0xFF7FD9B8);

  static Color cardBorder = Colors.white.withValues(alpha: 0.09);
  static Color subtleBorder = Colors.white.withValues(alpha: 0.14);
  static Color glassBorder = Colors.white.withValues(alpha: 0.10);
  static Color glassFill = cardStart.withValues(alpha: 0.82);
  static Color secondaryButtonFill = Colors.white.withValues(alpha: 0.04);

  // Shared gradients
  static const RadialGradient topAmbientGradient = RadialGradient(
    center: Alignment(0.0, -1.0),
    radius: 1.05,
    colors: [ambientGlow, background],
    stops: [0.0, 0.68],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardStart, cardEnd],
  );

  static LinearGradient accentSoftCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF121C0D),
      const Color(0xFF172611),
    ],
  );
}

abstract final class InchbyDimens {
  static const double phoneFrameWidth = 396.0;
  static const double phoneFrameHeight = 844.0;
  static const double phoneBreakpoint = 480.0;
  static const double phoneCornerRadius = 40.0;

  static const double cardRadius = 18.0;
  static const double cardPadding = 20.0;
  static const double sectionGap = 16.0;
  static const double screenHorizontalPadding = 20.0;

  static const double primaryButtonHeight = 54.0;
  static const double secondaryButtonHeight = 48.0;
  static const double buttonRadius = 14.0;
}

abstract final class InchbyTypography {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle heroNumber(TextTheme base, {double size = 64}) {
    return (base.displayLarge ?? const TextStyle()).copyWith(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: InchbyColors.textPrimary,
      letterSpacing: -2.2,
      height: 0.96,
      fontFeatures: tabular,
    );
  }

  static TextStyle metric(TextTheme base, {double size = 24, Color? color}) {
    return (base.headlineSmall ?? const TextStyle()).copyWith(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: color ?? InchbyColors.textPrimary,
      letterSpacing: -0.6,
      fontFeatures: tabular,
    );
  }

  static TextStyle heading(TextTheme base, {double size = 22}) {
    return (base.headlineSmall ?? const TextStyle()).copyWith(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: InchbyColors.textPrimary,
      letterSpacing: -0.5,
      height: 1.15,
    );
  }

  static TextStyle eyebrow(TextTheme base, {Color? color}) {
    return (base.labelMedium ?? const TextStyle()).copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: color ?? InchbyColors.textSecondary,
    );
  }
}

ThemeData buildInchbyTheme(TextTheme manropeBase) {
  final textTheme = manropeBase.apply(
    bodyColor: InchbyColors.textPrimary,
    displayColor: InchbyColors.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: InchbyColors.background,
    colorScheme: const ColorScheme.dark(
      primary: InchbyColors.accent,
      onPrimary: InchbyColors.accentInk,
      secondary: InchbyColors.accent,
      onSecondary: InchbyColors.accentInk,
      surface: InchbyColors.cardStart,
      onSurface: InchbyColors.textPrimary,
      surfaceContainerHighest: InchbyColors.cardEnd,
      outline: Color(0x17FFFFFF),
    ),
    textTheme: textTheme,
    splashColor: InchbyColors.accent.withValues(alpha: 0.12),
    highlightColor: InchbyColors.accent.withValues(alpha: 0.06),
    dividerColor: Colors.white.withValues(alpha: 0.08),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.04),
      hintStyle: textTheme.bodyMedium?.copyWith(color: InchbyColors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: InchbyColors.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: InchbyColors.cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: InchbyColors.accent.withValues(alpha: 0.65), width: 1.2),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: InchbyColors.cardStart,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}
