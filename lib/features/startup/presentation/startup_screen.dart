import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../l10n/app_localizations.dart';

class StartupScreen extends ConsumerWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeMode themeMode = ref.watch(themeModeControllerProvider);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const Gap(AppSpacing.lg),
                const AppLogo(textAlign: TextAlign.center),
                const Gap(AppSpacing.sm),
                Text(
                  l10n.appTagline,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const Gap(AppSpacing.sm),
                Text(
                  l10n.startupBody,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                const Gap(AppSpacing.lg),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.themeModeLabel, style: textTheme.titleMedium),
                      const Gap(AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            avatar: const Icon(PhosphorIconsRegular.deviceMobile),
                            label: Text(l10n.themeModeSystem),
                            selected: themeMode == ThemeMode.system,
                            onSelected: (_) => ref
                                .read(themeModeControllerProvider.notifier)
                                .setThemeMode(ThemeMode.system),
                          ),
                          ChoiceChip(
                            avatar: const Icon(PhosphorIconsRegular.sun),
                            label: Text(l10n.themeModeLight),
                            selected: themeMode == ThemeMode.light,
                            onSelected: (_) => ref
                                .read(themeModeControllerProvider.notifier)
                                .setThemeMode(ThemeMode.light),
                          ),
                          ChoiceChip(
                            avatar: const Icon(PhosphorIconsRegular.moon),
                            label: Text(l10n.themeModeDark),
                            selected: themeMode == ThemeMode.dark,
                            onSelected: (_) => ref
                                .read(themeModeControllerProvider.notifier)
                                .setThemeMode(ThemeMode.dark),
                          ),
                        ],
                      ),
                      const Gap(AppSpacing.xs),
                      Text(
                        l10n.themeModeSystemHint,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
