import 'package:material_ui/material_ui.dart';

/// Paleta con roles semanticos. Los widgets no deben usar estos valores sueltos:
/// deben leer [ThemeData] o [AppSemanticColors].
abstract final class AppColors {
  // Claro
  static const Color lightBackground = Color(0xFFF7F8F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1B1F1D);
  static const Color lightTextSecondary = Color(0xFF5A6460);
  static const Color lightPrimary = Color(0xFF2F8F83);
  static const Color lightAccent = Color(0xFFF2A65A);
  static const Color lightSuccess = Color(0xFF3FA66B);
  static const Color lightWarning = Color(0xFFE0A526);
  static const Color lightError = Color(0xFFD64550);
  static const Color lightBorder = Color(0xFFE4E8E5);

  /// Tono mas profundo del primario para rellenos con texto blanco (AA).
  static const Color lightPrimaryStrong = Color(0xFF1F6B62);
  static const Color lightErrorText = Color(0xFFA33A44);
  static const Color lightSuccessText = Color(0xFF1F6B3A);
  static const Color lightWarningText = Color(0xFF6B4F0E);

  // Oscuro
  static const Color darkBackground = Color(0xFF121614);
  static const Color darkSurface = Color(0xFF1B211E);
  static const Color darkSurfaceElevated = Color(0xFF232A27);
  static const Color darkText = Color(0xFFE8ECEA);
  static const Color darkTextSecondary = Color(0xFFA3ADA8);
  static const Color darkPrimary = Color(0xFF4FB3A5);
  static const Color darkAccent = Color(0xFFF2B574);
  static const Color darkBorder = Color(0xFF2D3632);
  static const Color darkSuccess = Color(0xFF7DCEA0);
  static const Color darkWarning = Color(0xFFF2D48A);
  static const Color darkError = Color(0xFFF0A0A6);

  // Niveles
  static const Color beginner = Color(0xFF3FA66B);
  static const Color intermediate = Color(0xFFE0A526);
  static const Color advanced = Color(0xFFE07A5F);

  static const Color lightBeginnerContainer = Color(0xFFE5F4EA);
  static const Color lightBeginnerOnContainer = Color(0xFF1F6B3A);
  static const Color lightIntermediateContainer = Color(0xFFF8EFD6);
  static const Color lightIntermediateOnContainer = Color(0xFF6B4F0E);
  static const Color lightAdvancedContainer = Color(0xFFF8E4E0);
  static const Color lightAdvancedOnContainer = Color(0xFFA33E32);

  static const Color darkBeginnerContainer = Color(0xFF1E3A2A);
  static const Color darkBeginnerOnContainer = Color(0xFFB7E0C4);
  static const Color darkIntermediateContainer = Color(0xFF3A3118);
  static const Color darkIntermediateOnContainer = Color(0xFFF2D48A);
  static const Color darkAdvancedContainer = Color(0xFF3A2220);
  static const Color darkAdvancedOnContainer = Color(0xFFF0B2AA);
}
