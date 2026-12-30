import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/level_chip.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';

class DesignGalleryScreen extends ConsumerWidget {
  const DesignGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeMode themeMode = ref.watch(themeModeControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.designGalleryTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.sm),
        children: [
          Text(
            l10n.designGallerySubtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Gap(AppSpacing.sm),
          Text(l10n.themeModeLabel, style: Theme.of(context).textTheme.titleMedium),
          const Gap(AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: Text(l10n.themeModeSystem),
                selected: themeMode == ThemeMode.system,
                onSelected: (_) => ref
                    .read(themeModeControllerProvider.notifier)
                    .setThemeMode(ThemeMode.system),
              ),
              ChoiceChip(
                label: Text(l10n.themeModeLight),
                selected: themeMode == ThemeMode.light,
                onSelected: (_) => ref
                    .read(themeModeControllerProvider.notifier)
                    .setThemeMode(ThemeMode.light),
              ),
              ChoiceChip(
                label: Text(l10n.themeModeDark),
                selected: themeMode == ThemeMode.dark,
                onSelected: (_) => ref
                    .read(themeModeControllerProvider.notifier)
                    .setThemeMode(ThemeMode.dark),
              ),
            ],
          ),
          const Gap(AppSpacing.md),
          _ThemePreview(
            title: l10n.themePreviewLight,
            theme: AppTheme.light(),
          ),
          const Gap(AppSpacing.md),
          _ThemePreview(
            title: l10n.themePreviewDark,
            theme: AppTheme.dark(),
          ),
          const Gap(AppSpacing.xl),
        ],
      ),
    );
  }
}

class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.title, required this.theme});

  final String title;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final AppLocalizations l10n = AppLocalizations.of(context);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  const Gap(AppSpacing.md),
                  SectionHeader(title: l10n.designSectionBrand),
                  const AppLogo(),
                  const Gap(AppSpacing.md),
                  SectionHeader(title: l10n.designSectionButtons),
                  PrimaryButton(
                    label: l10n.primaryAction,
                    onPressed: () {},
                  ),
                  const Gap(AppSpacing.xs),
                  SecondaryButton(
                    label: l10n.secondaryAction,
                    onPressed: () {},
                  ),
                  const Gap(AppSpacing.xs),
                  PrimaryButton(
                    label: l10n.loadingButton,
                    onPressed: () {},
                    isLoading: true,
                  ),
                  const Gap(AppSpacing.xs),
                  PrimaryButton(
                    label: l10n.disabledLabel,
                    onPressed: null,
                  ),
                  const Gap(AppSpacing.md),
                  SectionHeader(
                    title: l10n.designSectionFields,
                    actionLabel: l10n.sectionAction,
                    onAction: () {},
                  ),
                  AppTextField(
                    label: l10n.emailLabel,
                    hint: l10n.emailHint,
                    helperText: l10n.emailHelper,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(PhosphorIconsRegular.envelopeSimple),
                  ),
                  const Gap(AppSpacing.sm),
                  AppTextField(
                    label: l10n.emailLabel,
                    errorText: l10n.emailError,
                    prefixIcon: const Icon(PhosphorIconsRegular.envelopeSimple),
                  ),
                  const Gap(AppSpacing.sm),
                  PasswordField(
                    label: l10n.passwordLabel,
                    helperText: l10n.passwordHelper,
                  ),
                  const Gap(AppSpacing.md),
                  SectionHeader(title: l10n.designSectionCards),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.sampleCardTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        const Gap(AppSpacing.xs),
                        Text(
                          l10n.sampleCardBody,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const Gap(AppSpacing.sm),
                        const Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            LevelChip(level: RoutineLevel.beginner),
                            LevelChip(level: RoutineLevel.intermediate),
                            LevelChip(level: RoutineLevel.advanced),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.md),
                  SectionHeader(title: l10n.designSectionFeedback),
                  EmptyState(
                    icon: PhosphorIconsRegular.barbell,
                    title: l10n.emptyTitle,
                    message: l10n.emptyMessage,
                    actionLabel: l10n.emptyAction,
                    onAction: () {},
                  ),
                  ErrorState(
                    message: l10n.errorMessage,
                    onRetry: () {},
                  ),
                  const LoadingSkeletonList(itemCount: 2),
                  const Gap(AppSpacing.md),
                  SectionHeader(title: l10n.designSectionNavigation),
                  _GalleryBottomNav(l10n: l10n),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GalleryBottomNav extends StatefulWidget {
  const _GalleryBottomNav({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_GalleryBottomNav> createState() => _GalleryBottomNavState();
}

class _GalleryBottomNavState extends State<_GalleryBottomNav> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(
      currentIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      items: [
        AppBottomNavItem(
          icon: PhosphorIconsRegular.house,
          selectedIcon: PhosphorIconsFill.house,
          label: widget.l10n.navHome,
        ),
        AppBottomNavItem(
          icon: PhosphorIconsRegular.barbell,
          selectedIcon: PhosphorIconsFill.barbell,
          label: widget.l10n.navRoutines,
        ),
        AppBottomNavItem(
          icon: PhosphorIconsRegular.users,
          selectedIcon: PhosphorIconsFill.users,
          label: widget.l10n.navMeetups,
        ),
        AppBottomNavItem(
          icon: PhosphorIconsRegular.user,
          selectedIcon: PhosphorIconsFill.user,
          label: widget.l10n.navProfile,
        ),
      ],
    );
  }
}
