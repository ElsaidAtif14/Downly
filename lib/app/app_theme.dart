import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class DownlyTheme {
  const DownlyTheme._();

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final secondary = isDark
        ? AppColors.darkSecondary
        : AppColors.lightSecondary;
    final onSurface = isDark
        ? AppColors.darkOnSurface
        : AppColors.lightOnSurface;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceElevated = isDark
        ? AppColors.darkSurfaceElevated
        : AppColors.lightSurfaceElevated;
    final outlineSubtle = isDark
        ? AppColors.darkOutlineSubtle
        : AppColors.lightOutlineSubtle;

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.coralRed,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: isDark
              ? AppColors.darkOnPrimary
              : AppColors.lightOnPrimary,
          primaryContainer: isDark
              ? AppColors.darkPrimaryContainer
              : AppColors.lightPrimaryContainer,
          onPrimaryContainer: isDark
              ? AppColors.darkOnPrimaryContainer
              : AppColors.lightOnPrimaryContainer,
          secondary: secondary,
          onSecondary: isDark
              ? AppColors.darkOnSecondary
              : AppColors.lightOnSecondary,
          secondaryContainer: isDark
              ? AppColors.darkSecondaryContainer
              : AppColors.lightSecondaryContainer,
          onSecondaryContainer: isDark
              ? AppColors.darkOnSecondaryContainer
              : AppColors.lightOnSecondaryContainer,
          surface: surface,
          onSurface: onSurface,
          onSurfaceVariant: isDark
              ? AppColors.darkOnSurfaceMuted
              : AppColors.lightOnSurfaceMuted,
          surfaceContainerLow: surface,
          surfaceContainer: surfaceElevated,
          surfaceContainerHighest: surfaceElevated,
          error: isDark ? AppColors.darkError : AppColors.lightError,
          outline: isDark ? AppColors.darkOutline : AppColors.lightOutline,
          outlineVariant: outlineSubtle,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      textTheme: AppTextStyles.forBrightness(brightness),
      iconTheme: IconThemeData(color: onSurface),
      dividerColor: outlineSubtle,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
