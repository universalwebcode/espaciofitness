import 'package:espacio_fitness/app.dart';
import 'package:espacio_fitness/core/providers/shared_preferences_provider.dart';
import 'package:espacio_fitness/core/router/app_router.dart';
import 'package:espacio_fitness/core/widgets/app_bottom_nav.dart';
import 'package:espacio_fitness/core/widgets/app_card.dart';
import 'package:espacio_fitness/core/widgets/app_logo.dart';
import 'package:espacio_fitness/core/widgets/app_text_field.dart';
import 'package:espacio_fitness/core/widgets/empty_state.dart';
import 'package:espacio_fitness/core/widgets/error_state.dart';
import 'package:espacio_fitness/core/widgets/level_chip.dart';
import 'package:espacio_fitness/core/widgets/loading_skeleton.dart';
import 'package:espacio_fitness/core/widgets/password_field.dart';
import 'package:espacio_fitness/core/widgets/primary_button.dart';
import 'package:espacio_fitness/core/widgets/secondary_button.dart';
import 'package:espacio_fitness/core/widgets/section_header.dart';
import 'package:espacio_fitness/features/design_gallery/presentation/design_gallery_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets(
    'la galeria de diseno muestra todos los componentes en ambos temas',
    (tester) async {
      final prefs = await mockPreferences();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProviderContainer container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const EspacioFitnessApp(),
        ),
      );
      await tester.pump();
      await tester.runAsync(GoogleFonts.pendingFonts);
      await tester.pump();

      container.read(appRouterProvider).go('/dev/design');
      await tester.pump();
      await tester.runAsync(GoogleFonts.pendingFonts);
      await tester.pump();

      expect(find.byType(DesignGalleryScreen), findsOneWidget);
      expect(find.text('Tema claro'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final Finder galleryScrollable = find.descendant(
        of: find.byType(DesignGalleryScreen),
        matching: find.byType(Scrollable),
      );

      Future<void> reveal(Finder finder) async {
        await tester.scrollUntilVisible(
          finder,
          300,
          scrollable: galleryScrollable.first,
        );
        await tester.pump();
      }

      await reveal(find.text('Tema claro'));
      expect(find.byType(AppLogo), findsWidgets);
      expect(find.byType(PrimaryButton), findsWidgets);
      expect(find.byType(SecondaryButton), findsWidgets);
      expect(find.byType(AppTextField), findsWidgets);
      expect(find.byType(PasswordField), findsWidgets);
      expect(find.byType(AppCard), findsWidgets);
      expect(find.byType(LevelChip), findsWidgets);

      await reveal(find.text('Tema oscuro'));
      expect(find.text('Tema oscuro'), findsOneWidget);

      await reveal(find.byType(EmptyState).last);
      expect(find.byType(EmptyState), findsWidgets);
      await reveal(find.byType(ErrorState).last);
      expect(find.byType(ErrorState), findsWidgets);
      await reveal(find.byType(LoadingSkeleton).last);
      expect(find.byType(LoadingSkeleton), findsWidgets);
      await reveal(find.byType(SectionHeader).last);
      expect(find.byType(SectionHeader), findsWidgets);
      await reveal(find.byType(AppBottomNav).last);
      expect(find.byType(AppBottomNav), findsWidgets);
      expect(tester.takeException(), isNull);

      await disposeApp(tester);
    },
  );
}
