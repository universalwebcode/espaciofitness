import 'package:espacio_fitness/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('la app arranca y muestra el login', (tester) async {
    await pumpEspacioApp(tester);

    expect(find.text(AppConfig.appName), findsWidgets);
    expect(find.text('Inicia sesion'), findsOneWidget);
    expect(find.byTooltip('Mostrar contrasena'), findsOneWidget);
    await disposeApp(tester);
  });
}
