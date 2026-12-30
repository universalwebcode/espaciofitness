import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/level_chip.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/routine_filters.dart';
import '../domain/routine_models.dart';
import 'member_nav.dart';
import 'routines_providers.dart';

class RoutinesListScreen extends ConsumerWidget {
  const RoutinesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RoutinesListState state = ref.watch(routinesListControllerProvider);
    final RoutinesListController controller = ref.read(
      routinesListControllerProvider.notifier,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navRoutines)),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            AppTextField(
              label: l10n.routineSearchLabel,
              hint: l10n.routineSearchHint,
              prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass),
              onChanged: (String value) => controller.setFilters(
                state.filters.copyWith(query: value),
              ),
            ),
            const Gap(AppSpacing.sm),
            _FilterRow(
              filters: state.filters,
              onChanged: controller.setFilters,
            ),
            if (state.fromCache && state.errorMessage != null) ...[
              const Gap(AppSpacing.sm),
              Text(
                state.errorMessage!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const Gap(AppSpacing.sm),
            Expanded(child: _RoutineListBody(state: state, onRetry: controller.load)),
          ],
        ),
      ),
      bottomNavigationBar: const MemberNavBar(currentIndex: 1),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.filters, required this.onChanged});

  final RoutineFilters filters;
  final ValueChanged<RoutineFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _Chip(
                label: l10n.filterAll,
                selected: filters.level == null,
                onTap: () => onChanged(filters.copyWith(clearLevel: true)),
              ),
              _Chip(
                label: l10n.levelBeginner,
                selected: filters.level == RoutineLevel.beginner,
                onTap: () => onChanged(
                  filters.copyWith(level: RoutineLevel.beginner),
                ),
              ),
              _Chip(
                label: l10n.levelIntermediate,
                selected: filters.level == RoutineLevel.intermediate,
                onTap: () => onChanged(
                  filters.copyWith(level: RoutineLevel.intermediate),
                ),
              ),
              _Chip(
                label: l10n.levelAdvanced,
                selected: filters.level == RoutineLevel.advanced,
                onTap: () => onChanged(
                  filters.copyWith(level: RoutineLevel.advanced),
                ),
              ),
            ],
          ),
        ),
        const Gap(AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _Chip(
                label: l10n.filterAllGoals,
                selected: filters.goal == null,
                onTap: () => onChanged(filters.copyWith(clearGoal: true)),
              ),
              for (final String goal in kRoutineGoals)
                _Chip(
                  label: _goalLabel(l10n, goal),
                  selected: filters.goal == goal,
                  onTap: () => onChanged(filters.copyWith(goal: goal)),
                ),
            ],
          ),
        ),
        const Gap(AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _Chip(
                label: l10n.filterAllDurations,
                selected: filters.duration == DurationFilter.all,
                onTap: () => onChanged(
                  filters.copyWith(duration: DurationFilter.all),
                ),
              ),
              _Chip(
                label: l10n.durationUpTo40,
                selected: filters.duration == DurationFilter.upTo40,
                onTap: () => onChanged(
                  filters.copyWith(duration: DurationFilter.upTo40),
                ),
              ),
              _Chip(
                label: l10n.duration41to50,
                selected: filters.duration == DurationFilter.from41To50,
                onTap: () => onChanged(
                  filters.copyWith(duration: DurationFilter.from41To50),
                ),
              ),
              _Chip(
                label: l10n.duration51to60,
                selected: filters.duration == DurationFilter.from51To60,
                onTap: () => onChanged(
                  filters.copyWith(duration: DurationFilter.from51To60),
                ),
              ),
              _Chip(
                label: l10n.durationOver60,
                selected: filters.duration == DurationFilter.over60,
                onTap: () => onChanged(
                  filters.copyWith(duration: DurationFilter.over60),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _RoutineListBody extends StatelessWidget {
  const _RoutineListBody({required this.state, required this.onRetry});

  final RoutinesListState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.isLoading && state.routines.isEmpty) {
      return const LoadingSkeletonList();
    }
    if (state.errorMessage != null && state.routines.isEmpty) {
      return ErrorState(message: state.errorMessage!, onRetry: onRetry);
    }
    final List<GymRoutineSummary> items = state.visible;
    if (items.isEmpty) {
      return EmptyState(
        icon: PhosphorIconsRegular.barbell,
        title: l10n.emptyTitle,
        message: state.routines.isEmpty
            ? l10n.emptyMessage
            : l10n.routineFilterEmpty,
        actionLabel: l10n.retryAction,
        onAction: onRetry,
      );
    }
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const Gap(AppSpacing.sm),
      itemBuilder: (context, index) {
        final GymRoutineSummary routine = items[index];
        return AppCard(
          onTap: () => context.push('/socio/rutinas/${routine.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(routine.title, style: Theme.of(context).textTheme.titleMedium),
              const Gap(AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  LevelChip(level: routine.level),
                  if (routine.estimatedMinutes != null)
                    Text(l10n.routineMinutes(routine.estimatedMinutes!)),
                  Text(l10n.routineExerciseCount(routine.exerciseCount)),
                  if (routine.goal != null && routine.goal!.isNotEmpty)
                    Text(_goalLabel(l10n, routine.goal!)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

String _goalLabel(AppLocalizations l10n, String goal) {
  return switch (goal.toLowerCase()) {
    'fuerza' => l10n.goalStrength,
    'hipertrofia' => l10n.goalHypertrophy,
    'resistencia' => l10n.goalEndurance,
    'perdida de grasa' => l10n.goalFatLoss,
    _ => goal,
  };
}
