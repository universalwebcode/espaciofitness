import 'package:espacio_fitness/core/providers/shared_preferences_provider.dart';
import 'package:espacio_fitness/core/theme/theme_mode_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parseThemeMode reconoce los valores persistidos', () {
    expect(parseThemeMode(null), ThemeMode.system);
    expect(parseThemeMode('light'), ThemeMode.light);
    expect(parseThemeMode('dark'), ThemeMode.dark);
    expect(parseThemeMode('otro'), ThemeMode.system);
  });

  test('el modo de tema se lee y se persiste', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(container.read(themeModeControllerProvider), ThemeMode.dark);

    await container
        .read(themeModeControllerProvider.notifier)
        .setThemeMode(ThemeMode.light);

    expect(container.read(themeModeControllerProvider), ThemeMode.light);
    expect(prefs.getString('theme_mode'), 'light');
  });
}
