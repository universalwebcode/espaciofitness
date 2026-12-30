import 'package:espacio_fitness/core/config/app_config.dart';
import 'package:espacio_fitness/core/theme/app_theme.dart';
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
import 'package:espacio_fitness/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<void> pumpComponent(
    WidgetTester tester, {
    required ThemeData theme,
    required Widget child,
  }) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pump();
  }

  for (final ThemeData theme in [AppTheme.light(), AppTheme.dark()]) {
    final String mode = theme.brightness == Brightness.dark ? 'oscuro' : 'claro';

    testWidgets('componentes base se renderizan en tema $mode', (tester) async {
      await pumpComponent(
        tester,
        theme: theme,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppLogo(),
            PrimaryButton(label: 'Continuar', onPressed: () {}),
            SecondaryButton(label: 'Cancelar', onPressed: () {}),
            const AppTextField(
              label: 'Correo',
              helperText: 'Ayuda',
            ),
            const PasswordField(label: 'Contrasena'),
            const AppCard(child: Text('Tarjeta')),
            const Wrap(
              children: [
                LevelChip(level: RoutineLevel.beginner),
                LevelChip(level: RoutineLevel.intermediate),
                LevelChip(level: RoutineLevel.advanced),
              ],
            ),
            EmptyState(
              icon: PhosphorIconsRegular.barbell,
              message: 'Sin datos',
              actionLabel: 'Actualizar',
              onAction: () {},
            ),
            ErrorState(message: 'Fallo', onRetry: () {}),
            const LoadingSkeleton(height: 24),
            SectionHeader(
              title: 'Seccion',
              actionLabel: 'Ver todo',
              onAction: () {},
            ),
            AppBottomNav(
              currentIndex: 0,
              onDestinationSelected: (_) {},
              items: const [
                AppBottomNavItem(
                  icon: PhosphorIconsRegular.house,
                  selectedIcon: PhosphorIconsFill.house,
                  label: 'Inicio',
                ),
                AppBottomNavItem(
                  icon: PhosphorIconsRegular.user,
                  selectedIcon: PhosphorIconsFill.user,
                  label: 'Perfil',
                ),
              ],
            ),
          ],
        ),
      );

      expect(find.text(AppConfig.appName), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);
      expect(find.text('Principiante'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }

  testWidgets('PasswordField muestra y oculta el texto', (tester) async {
    await pumpComponent(
      tester,
      theme: AppTheme.light(),
      child: const PasswordField(label: 'Contrasena'),
    );

    EditableText editable = tester.widget(find.byType(EditableText));
    expect(editable.obscureText, isTrue);

    await tester.tap(find.byType(IconButton));
    await tester.pump();

    editable = tester.widget(find.byType(EditableText));
    expect(editable.obscureText, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
