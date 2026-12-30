import 'package:espacio_fitness/app.dart';
import 'package:espacio_fitness/core/providers/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> mockPreferences([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> pumpEspacioApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Size surfaceSize = const Size(390, 844),
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final SharedPreferences preferences = await mockPreferences(prefs);
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const EspacioFitnessApp(),
    ),
  );
  await tester.pump();
  await tester.runAsync(GoogleFonts.pendingFonts);
  await tester.pump();
}

Future<void> disposeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}
