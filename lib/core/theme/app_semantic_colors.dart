import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Colores semanticos que Material 3 no cubre: exito, advertencia y niveles.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.accent,
    required this.onAccent,
    required this.beginner,
    required this.onBeginner,
    required this.beginnerContainer,
    required this.intermediate,
    required this.onIntermediate,
    required this.intermediateContainer,
    required this.advanced,
    required this.onAdvanced,
    required this.advancedContainer,
    required this.border,
    required this.elevatedSurface,
    required this.primaryStrong,
    required this.onPrimaryStrong,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color accent;
  final Color onAccent;
  final Color beginner;
  final Color onBeginner;
  final Color beginnerContainer;
  final Color intermediate;
  final Color onIntermediate;
  final Color intermediateContainer;
  final Color advanced;
  final Color onAdvanced;
  final Color advancedContainer;
  final Color border;
  final Color elevatedSurface;
  final Color primaryStrong;
  final Color onPrimaryStrong;

  static const AppSemanticColors light = AppSemanticColors(
    success: AppColors.lightSuccess,
    onSuccess: AppColors.lightSuccessText,
    successContainer: AppColors.lightBeginnerContainer,
    warning: AppColors.lightWarning,
    onWarning: AppColors.lightWarningText,
    warningContainer: AppColors.lightIntermediateContainer,
    accent: AppColors.lightAccent,
    onAccent: AppColors.lightText,
    beginner: AppColors.beginner,
    onBeginner: AppColors.lightBeginnerOnContainer,
    beginnerContainer: AppColors.lightBeginnerContainer,
    intermediate: AppColors.intermediate,
    onIntermediate: AppColors.lightIntermediateOnContainer,
    intermediateContainer: AppColors.lightIntermediateContainer,
    advanced: AppColors.advanced,
    onAdvanced: AppColors.lightAdvancedOnContainer,
    advancedContainer: AppColors.lightAdvancedContainer,
    border: AppColors.lightBorder,
    elevatedSurface: AppColors.lightSurface,
    primaryStrong: AppColors.lightPrimaryStrong,
    onPrimaryStrong: Color(0xFFFFFFFF),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: AppColors.darkSuccess,
    onSuccess: AppColors.darkSuccess,
    successContainer: AppColors.darkBeginnerContainer,
    warning: AppColors.darkWarning,
    onWarning: AppColors.darkWarning,
    warningContainer: AppColors.darkIntermediateContainer,
    accent: AppColors.darkAccent,
    onAccent: AppColors.darkBackground,
    beginner: AppColors.darkSuccess,
    onBeginner: AppColors.darkBeginnerOnContainer,
    beginnerContainer: AppColors.darkBeginnerContainer,
    intermediate: AppColors.darkWarning,
    onIntermediate: AppColors.darkIntermediateOnContainer,
    intermediateContainer: AppColors.darkIntermediateContainer,
    advanced: AppColors.darkAdvancedOnContainer,
    onAdvanced: AppColors.darkAdvancedOnContainer,
    advancedContainer: AppColors.darkAdvancedContainer,
    border: AppColors.darkBorder,
    elevatedSurface: AppColors.darkSurfaceElevated,
    primaryStrong: AppColors.darkPrimary,
    onPrimaryStrong: AppColors.darkBackground,
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? accent,
    Color? onAccent,
    Color? beginner,
    Color? onBeginner,
    Color? beginnerContainer,
    Color? intermediate,
    Color? onIntermediate,
    Color? intermediateContainer,
    Color? advanced,
    Color? onAdvanced,
    Color? advancedContainer,
    Color? border,
    Color? elevatedSurface,
    Color? primaryStrong,
    Color? onPrimaryStrong,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      beginner: beginner ?? this.beginner,
      onBeginner: onBeginner ?? this.onBeginner,
      beginnerContainer: beginnerContainer ?? this.beginnerContainer,
      intermediate: intermediate ?? this.intermediate,
      onIntermediate: onIntermediate ?? this.onIntermediate,
      intermediateContainer:
          intermediateContainer ?? this.intermediateContainer,
      advanced: advanced ?? this.advanced,
      onAdvanced: onAdvanced ?? this.onAdvanced,
      advancedContainer: advancedContainer ?? this.advancedContainer,
      border: border ?? this.border,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      primaryStrong: primaryStrong ?? this.primaryStrong,
      onPrimaryStrong: onPrimaryStrong ?? this.onPrimaryStrong,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) {
      return this;
    }
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      beginner: Color.lerp(beginner, other.beginner, t)!,
      onBeginner: Color.lerp(onBeginner, other.onBeginner, t)!,
      beginnerContainer: Color.lerp(
        beginnerContainer,
        other.beginnerContainer,
        t,
      )!,
      intermediate: Color.lerp(intermediate, other.intermediate, t)!,
      onIntermediate: Color.lerp(onIntermediate, other.onIntermediate, t)!,
      intermediateContainer: Color.lerp(
        intermediateContainer,
        other.intermediateContainer,
        t,
      )!,
      advanced: Color.lerp(advanced, other.advanced, t)!,
      onAdvanced: Color.lerp(onAdvanced, other.onAdvanced, t)!,
      advancedContainer: Color.lerp(
        advancedContainer,
        other.advancedContainer,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      primaryStrong: Color.lerp(primaryStrong, other.primaryStrong, t)!,
      onPrimaryStrong: Color.lerp(onPrimaryStrong, other.onPrimaryStrong, t)!,
    );
  }
}

extension AppSemanticColorsX on BuildContext {
  AppSemanticColors get semanticColors {
    return Theme.of(this).extension<AppSemanticColors>() ??
        (Theme.of(this).brightness == Brightness.dark
            ? AppSemanticColors.dark
            : AppSemanticColors.light);
  }
}
