import 'package:espacio_fitness/app.dart';
import 'package:espacio_fitness/core/providers/shared_preferences_provider.dart';
import 'package:espacio_fitness/features/auth/domain/auth_session_state.dart';
import 'package:espacio_fitness/features/auth/domain/gym_membership.dart';
import 'package:espacio_fitness/features/auth/presentation/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';
import '../helpers/stub_auth_controller.dart';

Future<void> pumpWithAuth(
  WidgetTester tester,
  AuthSessionState auth,
) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final prefs = await mockPreferences();
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(() => StubAuthController(auth)),
      ],
      child: const EspacioFitnessApp(),
    ),
  );
  await tester.pump();
  await tester.runAsync(GoogleFonts.pendingFonts);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('login muestra un error amable si las credenciales fallan', (
    tester,
  ) async {
    await pumpWithAuth(tester, const AuthSessionState.signedOut());

    expect(find.text('Inicia sesion'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'socio@correo.test');
    await tester.enterText(find.byType(TextField).last, 'clave-incorrecta');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Correo o contrasena incorrectos.'), findsOneWidget);
    expect(find.textContaining('no existe'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('el primer ingreso obliga a crear una contrasena', (tester) async {
    await pumpWithAuth(
      tester,
      const AuthSessionState(
        status: AuthStatus.authenticated,
        mustChangePassword: true,
        memberships: <GymMembership>[
          GymMembership(
            gymId: 'gym-a',
            gymName: 'Espacio Norte',
            role: 'member',
            status: 'active',
          ),
        ],
        activeGymId: 'gym-a',
      ),
    );

    expect(find.text('Crea tu contrasena'), findsOneWidget);
    expect(find.text('Tu espacio de entrenamiento'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('si hay varios gimnasios muestra el selector', (tester) async {
    await pumpWithAuth(
      tester,
      const AuthSessionState(
        status: AuthStatus.authenticated,
        memberships: <GymMembership>[
          GymMembership(
            gymId: 'gym-a',
            gymName: 'Espacio Norte',
            role: 'member',
            status: 'active',
          ),
          GymMembership(
            gymId: 'gym-b',
            gymName: 'Espacio Sur',
            role: 'member',
            status: 'active',
          ),
        ],
      ),
    );

    expect(find.text('En cual quieres entrar?'), findsOneWidget);
    expect(find.text('Espacio Norte'), findsOneWidget);
    expect(find.text('Espacio Sur'), findsOneWidget);
    await disposeApp(tester);
  });
}
