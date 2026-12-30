import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/level_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../../routines/domain/routine_models.dart';
import '../../routines/presentation/routines_providers.dart';
import '../domain/auth_session_state.dart';
import 'auth_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  RoutineLevel? _trainingLevel;
  bool _levelLoaded = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_loadLevel);
  }

  Future<void> _loadLevel() async {
    final String? userId = ref.read(authControllerProvider).userId;
    if (userId == null) {
      return;
    }
    try {
      final level = await ref.read(routinesRepositoryProvider).fetchTrainingLevel(userId);
      if (!mounted) {
        return;
      }
      setState(() {
        _trainingLevel = level.raw == null ? null : parseRoutineLevel(level.raw);
        _levelLoaded = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _levelLoaded = true);
      }
    }
  }

  Future<void> _saveLevel(RoutineLevel? level) async {
    final String? userId = ref.read(authControllerProvider).userId;
    if (userId == null) {
      return;
    }
    setState(() => _trainingLevel = level);
    try {
      await ref.read(routinesRepositoryProvider).saveTrainingLevel(
        userId: userId,
        level: level?.name,
      );
    } catch (_) {
      if (mounted) {
        await _loadLevel();
      }
    }
  }

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthSessionState auth = ref.watch(authControllerProvider);
    final ThemeMode themeMode = ref.watch(themeModeControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(auth.email ?? '', style: Theme.of(context).textTheme.titleMedium),
                  const Gap(AppSpacing.xs),
                  Text(auth.activeMembership?.gymName ?? ''),
                ],
              ),
            ),
            const Gap(AppSpacing.md),
            Text(l10n.myLevelLabel, style: Theme.of(context).textTheme.titleMedium),
            const Gap(AppSpacing.xs),
            Text(l10n.myLevelHelper),
            const Gap(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: Text(l10n.myLevelUnset),
                  selected: _levelLoaded && _trainingLevel == null,
                  onSelected: (_) => _saveLevel(null),
                ),
                ChoiceChip(
                  label: Text(l10n.levelBeginner),
                  selected: _trainingLevel == RoutineLevel.beginner,
                  onSelected: (_) => _saveLevel(RoutineLevel.beginner),
                ),
                ChoiceChip(
                  label: Text(l10n.levelIntermediate),
                  selected: _trainingLevel == RoutineLevel.intermediate,
                  onSelected: (_) => _saveLevel(RoutineLevel.intermediate),
                ),
                ChoiceChip(
                  label: Text(l10n.levelAdvanced),
                  selected: _trainingLevel == RoutineLevel.advanced,
                  onSelected: (_) => _saveLevel(RoutineLevel.advanced),
                ),
              ],
            ),
            const Gap(AppSpacing.lg),
            Text(l10n.changePasswordTitle, style: Theme.of(context).textTheme.titleMedium),
            const Gap(AppSpacing.sm),
            PasswordField(label: l10n.currentPasswordLabel, controller: _current),
            const Gap(AppSpacing.sm),
            PasswordField(label: l10n.newPasswordLabel, controller: _next),
            const Gap(AppSpacing.sm),
            PasswordField(label: l10n.confirmPasswordLabel, controller: _confirm),
            if (auth.errorMessage != null) ...[
              const Gap(AppSpacing.sm),
              Text(
                auth.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (auth.infoMessage != null) ...[
              const Gap(AppSpacing.sm),
              Text(auth.infoMessage!),
            ],
            const Gap(AppSpacing.sm),
            PrimaryButton(
              label: l10n.savePasswordAction,
              isLoading: auth.isBusy,
              onPressed: () => ref.read(authControllerProvider.notifier).changePassword(
                currentPassword: _current.text,
                newPassword: _next.text,
                confirmation: _confirm.text,
              ),
            ),
            const Gap(AppSpacing.lg),
            Text(l10n.themeModeLabel, style: Theme.of(context).textTheme.titleMedium),
            const Gap(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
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
            const Gap(AppSpacing.lg),
            SecondaryButton(
              label: l10n.signOutAction,
              icon: PhosphorIconsRegular.signOut,
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).signOut();
                if (context.mounted) {
                  context.go('/login');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
