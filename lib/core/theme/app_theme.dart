import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_semantic_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(
    brightness: Brightness.light,
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    text: AppColors.lightText,
    secondary: AppColors.lightTextSecondary,
    primary: AppColors.lightPrimary,
    onPrimary: const Color(0xFFFFFFFF),
    accent: AppColors.lightAccent,
    error: AppColors.lightErrorText,
    onError: const Color(0xFFFFFFFF),
    border: AppColors.lightBorder,
    semantic: AppSemanticColors.light,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    text: AppColors.darkText,
    secondary: AppColors.darkTextSecondary,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkBackground,
    accent: AppColors.darkAccent,
    error: AppColors.darkError,
    onError: AppColors.darkBackground,
    border: AppColors.darkBorder,
    semantic: AppSemanticColors.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color text,
    required Color secondary,
    required Color primary,
    required Color onPrimary,
    required Color accent,
    required Color error,
    required Color onError,
    required Color border,
    required AppSemanticColors semantic,
  }) {
    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: semantic.primaryStrong.withValues(alpha: 0.16),
      onPrimaryContainer: text,
      secondary: accent,
      onSecondary: brightness == Brightness.light
          ? AppColors.lightText
          : AppColors.darkBackground,
      secondaryContainer: accent.withValues(alpha: 0.20),
      onSecondaryContainer: text,
      tertiary: semantic.success,
      onTertiary: brightness == Brightness.light
          ? AppColors.lightText
          : AppColors.darkBackground,
      tertiaryContainer: semantic.successContainer,
      onTertiaryContainer: semantic.onSuccess,
      error: error,
      onError: onError,
      errorContainer: error.withValues(alpha: 0.14),
      onErrorContainer: error,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: secondary,
      outline: border,
      outlineVariant: border,
      shadow: const Color(0xFF1B1F1D),
      scrim: const Color(0xFF1B1F1D),
      inverseSurface: brightness == Brightness.light
          ? AppColors.darkSurface
          : AppColors.lightSurface,
      onInverseSurface: brightness == Brightness.light
          ? AppColors.darkText
          : AppColors.lightText,
      inversePrimary: brightness == Brightness.light
          ? AppColors.darkPrimary
          : AppColors.lightPrimary,
      surfaceTint: primary,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: brightness == Brightness.light
          ? AppColors.lightBackground
          : AppColors.darkSurfaceElevated,
      surfaceContainerHigh: semantic.elevatedSurface,
      surfaceContainerHighest: semantic.elevatedSurface,
    );

    final TextTheme textTheme = AppTypography.textTheme(
      text: text,
      secondary: secondary,
    );

    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.input),
      borderSide: BorderSide(color: border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[semantic],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: border),
        ),
      ),
      dividerColor: border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: error, width: 1.5),
        ),
        labelStyle: textTheme.bodyLarge,
        hintStyle: textTheme.bodyMedium,
        helperStyle: textTheme.bodyMedium,
        errorStyle: textTheme.bodyMedium?.copyWith(color: error),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
          backgroundColor: semantic.primaryStrong,
          foregroundColor: semantic.onPrimaryStrong,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.button),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
          foregroundColor: text,
          side: BorderSide(color: border),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.button),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.16),
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? text : secondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
      ),
    );
  }
}
