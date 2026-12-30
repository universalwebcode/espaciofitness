import 'package:espacio_fitness/app.dart';
import 'package:espacio_fitness/core/providers/shared_preferences_provider.dart';
import 'package:espacio_fitness/features/auth/domain/auth_session_state.dart';
import 'package:espacio_fitness/features/auth/domain/gym_membership.dart';
import 'package:espacio_fitness/features/auth/presentation/auth_controller.dart';
import 'package:espacio_fitness/features/routines/presentation/routines_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';
import '../helpers/stub_auth_controller.dart';
import '../helpers/stub_routines_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('la lista de rutinas muestra tarjetas y filtra por nivel', (
    tester,
  ) async {
    final prefs = await mockPreferences();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(
            () => StubAuthController(
              const AuthSessionState(
                status: AuthStatus.authenticated,
                userId: 'user-1',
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
            ),
          ),
          routinesListControllerProvider.overrideWith(
            () => StubRoutinesListController(sampleRoutinesState()),
          ),
        ],
        child: const EspacioFitnessApp(),
      ),
    );
    await tester.pump();
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rutinas'));
    await tester.pumpAndSettle();

    expect(find.text('Fuerza Norte'), findsOneWidget);
    expect(find.text('Base principiante'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Principiante'));
    await tester.pumpAndSettle();

    expect(find.text('Base principiante'), findsOneWidget);
    expect(find.text('Fuerza Norte'), findsNothing);
    await disposeApp(tester);
  });
}
