import 'package:espacio_fitness/core/theme/app_colors.dart';
import 'package:espacio_fitness/core/theme/app_semantic_colors.dart';
import 'package:espacio_fitness/core/theme/app_theme.dart';
import 'package:espacio_fitness/core/utils/contrast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('el texto principal y secundario cumplen contraste AA en claro', () {
    expect(
      Contrast.meetsAaNormalText(AppColors.lightText, AppColors.lightBackground),
      isTrue,
    );
    expect(
      Contrast.meetsAaNormalText(AppColors.lightText, AppColors.lightSurface),
      isTrue,
    );
    expect(
      Contrast.meetsAaNormalText(
        AppColors.lightTextSecondary,
        AppColors.lightBackground,
      ),
      isTrue,
    );
    expect(
      Contrast.meetsAaNormalText(
        AppColors.lightTextSecondary,
        AppColors.lightSurface,
      ),
      isTrue,
    );
  });

  test('el texto principal y secundario cumplen contraste AA en oscuro', () {
    expect(
      Contrast.meetsAaNormalText(AppColors.darkText, AppColors.darkBackground),
      isTrue,
    );
    expect(
      Contrast.meetsAaNormalText(AppColors.darkText, AppColors.darkSurface),
      isTrue,
    );
    expect(
      Contrast.meetsAaNormalText(
        AppColors.darkText,
        AppColors.darkSurfaceElevated,
      ),
      isTrue,
    );
    expect(
      Contrast.meetsAaNormalText(
        AppColors.darkTextSecondary,
        AppColors.darkBackground,
      ),
      isTrue,
    );
    expect(
      Contrast.meetsAaNormalText(
        AppColors.darkTextSecondary,
        AppColors.darkSurface,
      ),
      isTrue,
    );
  });

  test('los temas claro y oscuro exponen ColorScheme y extension semantica', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();

    expect(light.colorScheme.brightness, Brightness.light);
    expect(dark.colorScheme.brightness, Brightness.dark);
    expect(light.extension<AppSemanticColors>(), isNotNull);
    expect(dark.extension<AppSemanticColors>(), isNotNull);
    expect(
      Contrast.meetsAaNormalText(
        light.colorScheme.onSurface,
        light.scaffoldBackgroundColor,
      ),
      isTrue,
    );
    expect(
      Contrast.meetsAaNormalText(
        dark.colorScheme.onSurface,
        dark.scaffoldBackgroundColor,
      ),
      isTrue,
    );
  });
}
