import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const displayLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 36,
    height: 44 / 36,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
  static const displayLargeMobile = TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
  );
  static const headlineLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
  );
  static const headlineMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.15,
  );
  // Mobile section screens use the Stitch headline-lg token for their page
  // titles; Material's headlineSmall slot is where those screens read it.
  static const headlineSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
  );
  static const titleLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
  );
  static const titleMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w600,
  );
  static const titleSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  );
  static const bodyLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    height: 22 / 15,
  );
  static const bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 20 / 14,
  );
  static const bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.1,
  );
  static const labelLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );
  static const labelMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
  static const labelSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );
  static const monoMedium = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const monoSmall = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static TextTheme forBrightness(Brightness brightness) {
    final foreground = brightness == Brightness.dark
        ? AppColors.darkOnSurface
        : AppColors.lightOnSurface;
    return TextTheme(
      displayLarge: displayLarge.copyWith(color: foreground),
      displayMedium: headlineLarge.copyWith(color: foreground),
      headlineLarge: headlineLarge.copyWith(color: foreground),
      headlineMedium: headlineMedium.copyWith(color: foreground),
      headlineSmall: headlineSmall.copyWith(color: foreground),
      titleLarge: titleLarge.copyWith(color: foreground),
      titleMedium: titleMedium.copyWith(color: foreground),
      titleSmall: titleSmall.copyWith(color: foreground),
      bodyLarge: bodyLarge.copyWith(color: foreground),
      bodyMedium: bodyMedium.copyWith(color: foreground),
      bodySmall: bodySmall.copyWith(color: foreground),
      labelLarge: labelLarge.copyWith(color: foreground),
      labelMedium: labelMedium.copyWith(color: foreground),
      labelSmall: labelSmall.copyWith(color: foreground),
    );
  }
}
