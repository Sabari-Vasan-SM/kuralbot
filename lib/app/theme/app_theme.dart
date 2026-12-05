import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Material 3 Expressive theme definitions for KuralBot (Stitch Design System).
abstract final class AppTheme {
  // Stitch brand & surface tokens
  static const Color mintGlow = Color(0xFFC8F5E3);
  static const Color mintWash = Color(0xFFE8FBF3);
  static const Color accentMint = Color(0xFF3CD19E);
  static const Color onAccentMint = Color(0xFF08291D);
  static const Color emeraldHighlight = Color(0xFF1B8A63);

  static const Color _lightScaffoldBg = Color(0xFFF7F8F9);
  static const Color _darkScaffoldBg = Color(0xFF0E1113);

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF111315),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE6FAF2),
    onPrimaryContainer: Color(0xFF0E523A),
    secondary: Color(0xFF137352),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFD7F7EB),
    onSecondaryContainer: Color(0xFF0E523A),
    tertiary: Color(0xFF3CD19E),
    onTertiary: Color(0xFF08291D),
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF7F8F9),
    surfaceContainer: Color(0xFFEFF3F4),
    surfaceContainerHigh: Color(0xFFE5EAEB),
    onSurface: Color(0xFF111315),
    onSurfaceVariant: Color(0xFF6B727A),
    outline: Color(0xFF8E959C),
    outlineVariant: Color(0xFFEAECEF),
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF4DD4A4),
    onPrimary: Color(0xFF08291D),
    primaryContainer: Color(0xFF163D30),
    onPrimaryContainer: Color(0xFFC8F5E3),
    secondary: Color(0xFF7BE4BE),
    onSecondary: Color(0xFF08291D),
    secondaryContainer: Color(0xFF1B4D3D),
    onSecondaryContainer: Color(0xFFD7F7EB),
    tertiary: Color(0xFF4DD4A4),
    onTertiary: Color(0xFF08291D),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF181C1F),
    surfaceContainerLow: Color(0xFF121618),
    surfaceContainer: Color(0xFF22282C),
    surfaceContainerHigh: Color(0xFF2C3338),
    onSurface: Color(0xFFF0F4F5),
    onSurfaceVariant: Color(0xFFA8B0B7),
    outline: Color(0xFF7D858C),
    outlineVariant: Color(0xFF2A3035),
  );

  /// Light theme for KuralBot.
  static ThemeData get light => _buildTheme(_lightColorScheme, _lightScaffoldBg);

  /// Dark theme for KuralBot.
  static ThemeData get dark => _buildTheme(_darkColorScheme, _darkScaffoldBg);

  static final TextStyle _tamilKuralBase = GoogleFonts.notoSansTamil(
    fontSize: 21,
    fontWeight: FontWeight.w600,
    height: 35 / 21,
  );

  static final TextStyle _tamilKuralSmBase = GoogleFonts.notoSansTamil(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 28 / 17,
  );

  static final TextStyle _tamilTitleBase = GoogleFonts.notoSansTamil(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 28 / 18,
  );

  static final TextStyle _tamilBodyBase = GoogleFonts.notoSansTamil(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 26 / 15,
  );

  static final TextStyle _tamilLabelBase = GoogleFonts.notoSansTamil(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 20 / 13,
  );

  /// Large Tamil couplet typography (21px / 35px line height).
  static TextStyle tamilKuralStyle(BuildContext context, {Color? color}) {
    final colorScheme = Theme.of(context).colorScheme;
    return _tamilKuralBase.copyWith(color: color ?? colorScheme.onSurface);
  }

  /// Compact Tamil couplet typography (17px / 28px line height).
  static TextStyle tamilKuralSmStyle(BuildContext context, {Color? color}) {
    final colorScheme = Theme.of(context).colorScheme;
    return _tamilKuralSmBase.copyWith(color: color ?? colorScheme.onSurface);
  }

  /// Backwards-compatible alias to [tamilKuralSmStyle].
  static TextStyle tamilCoupletStyle(BuildContext context, {Color? color}) =>
      tamilKuralSmStyle(context, color: color);

  /// Tamil section/chapter title typography (18px / 28px line height).
  static TextStyle tamilTitleStyle(BuildContext context, {Color? color}) {
    final colorScheme = Theme.of(context).colorScheme;
    return _tamilTitleBase.copyWith(color: color ?? colorScheme.onSurface);
  }

  /// Tamil explanation/body typography (15px / 26px line height).
  static TextStyle tamilBodyStyle(BuildContext context, {Color? color}) {
    final colorScheme = Theme.of(context).colorScheme;
    return _tamilBodyBase.copyWith(color: color ?? colorScheme.onSurface);
  }

  /// Tamil metadata/label typography (13px / 20px line height).
  static TextStyle tamilLabelStyle(BuildContext context, {Color? color}) {
    final colorScheme = Theme.of(context).colorScheme;
    return _tamilLabelBase.copyWith(color: color ?? colorScheme.onSurface);
  }

  /// Top mint atmosphere wash fading smoothly into the scaffold background.
  static BoxDecoration mintWashDecoration(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final scaffoldBg = theme.scaffoldBackgroundColor;

    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: const Alignment(0, 0.45),
        colors: [
          isDark ? colorScheme.primaryContainer.withValues(alpha: 0.35) : mintWash,
          scaffoldBg,
        ],
      ),
    );
  }

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    Color scaffoldBackgroundColor,
  ) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
    );

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.onPrimaryContainer);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
    );
  }
}
