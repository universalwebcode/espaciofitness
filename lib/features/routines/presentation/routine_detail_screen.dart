import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/level_chip.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/routines_repository.dart';
import '../domain/routine_models.dart';
import 'routines_providers.dart';

class RoutineDetailScreen extends ConsumerStatefulWidget {
  const RoutineDetailScreen({super.key, required this.routineId});

  final String routineId;

  @override
  ConsumerState<RoutineDetailScreen> createState() => _RoutineDetailScreenState();
}

class _RoutineDetailScreenState extends ConsumerState<RoutineDetailScreen> {
  late Future<RoutineDetail> _future;
  bool _busy = false;
  String? _message;
  bool _editing = false;
  final TextEditingController _title = TextEditingController();
  final TextEditingController _description = TextEditingController();
  List<RoutineExerciseItem> _draftExercises = const <RoutineExerciseItem>[];

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<RoutineDetail> _load() async {
    final String? gymId = ref.read(authControllerProvider).activeGymId;
    if (gymId == null) {
      throw const RoutinesException('No hay un gimnasio activo.');
    }
    final RoutineDetail detail = await ref
        .read(routinesRepositoryProvider)
        .fetchRoutine(gymId: gymId, routineId: widget.routineId);
    _title.text = detail.title;
    _description.text = detail.description ?? '';
    _draftExercises = detail.exercises;
    return detail;
  }

  Future<void> _start(RoutineDetail routine) async {
    final String? userId = ref.read(authControllerProvider).userId;
    if (userId == null) {
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await ref.read(routinesRepositoryProvider).startWorkout(
        routine: routine,
        userId: userId,
      );
      setState(() => _message = AppLocalizations.of(context).workoutStarted);
    } catch (_) {
      setState(() => _message = AppLocalizations.of(context).errorMessage);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _copy(RoutineDetail routine) async {
    final String? userId = ref.read(authControllerProvider).userId;
    if (userId == null) {
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final String newId = await ref.read(routinesRepositoryProvider).copyAsPersonal(
        source: routine,
        userId: userId,
      );
      if (mounted) {
        context.go('/socio/rutinas/$newId');
      }
    } catch (_) {
      setState(() => _message = AppLocalizations.of(context).errorMessage);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _save(RoutineDetail routine) async {
    setState(() => _busy = true);
    try {
      await ref.read(routinesRepositoryProvider).updatePersonalRoutine(
        routineId: routine.id,
        title: _title.text,
        description: _description.text,
        exercises: _draftExercises,
      );
      setState(() {
        _editing = false;
        _future = _load();
        _message = AppLocalizations.of(context).routineSaved;
      });
    } catch (_) {
      setState(() => _message = AppLocalizations.of(context).errorMessage);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? userId = ref.watch(authControllerProvider).userId;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.routineDetailTitle),
        leading: IconButton(
          tooltip: l10n.backAction,
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/socio/rutinas');
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: FutureBuilder<RoutineDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: LoadingSkeletonList(),
            );
          }
          if (snapshot.hasError || snapshot.data == null) {
            return ErrorState(
              message: snapshot.error?.toString() ?? l10n.errorMessage,
              onRetry: () => setState(() => _future = _load()),
            );
          }
          final RoutineDetail routine = snapshot.data!;
          final bool canEdit = routine.canEdit(userId);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              if (_editing) ...[
                AppTextField(label: l10n.routineTitleLabel, controller: _title),
                const Gap(AppSpacing.sm),
                AppTextField(
                  label: l10n.routineDescriptionLabel,
                  controller: _description,
                ),
              ] else ...[
                Text(routine.title, style: Theme.of(context).textTheme.headlineSmall),
                const Gap(AppSpacing.xs),
                LevelChip(level: routine.level),
                if (routine.description != null) ...[
                  const Gap(AppSpacing.sm),
                  Text(routine.description!),
                ],
              ],
              const Gap(AppSpacing.md),
              for (int i = 0; i < (_editing ? _draftExercises : routine.exercises).length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _ExerciseTile(
                    item: (_editing ? _draftExercises : routine.exercises)[i],
                    editing: _editing,
                    onChanged: (RoutineExerciseItem next) {
                      setState(() {
                        _draftExercises = <RoutineExerciseItem>[
                          for (int j = 0; j < _draftExercises.length; j++)
                            if (j == i) next else _draftExercises[j],
                        ];
                      });
                    },
                  ),
                ),
              if (_message != null) ...[
                Text(_message!),
                const Gap(AppSpacing.sm),
              ],
              PrimaryButton(
                label: l10n.startWorkoutAction,
                isLoading: _busy,
                onPressed: () => _start(routine),
              ),
              const Gap(AppSpacing.sm),
              if (routine.isGymRoutine)
                SecondaryButton(
                  label: l10n.saveAsMineAction,
                  onPressed: _busy ? null : () => _copy(routine),
                ),
              if (canEdit) ...[
                const Gap(AppSpacing.sm),
                SecondaryButton(
                  label: _editing ? l10n.saveRoutineAction : l10n.editRoutineAction,
                  onPressed: _busy
                      ? null
                      : () {
                          if (_editing) {
                            _save(routine);
                          } else {
                            setState(() => _editing = true);
                          }
                        },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({
    required this.item,
    required this.editing,
    required this.onChanged,
  });

  final RoutineExerciseItem item;
  final bool editing;
  final ValueChanged<RoutineExerciseItem> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppCard(
      onTap: editing ? null : () => context.push('/socio/ejercicios/${item.exerciseId}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${item.position}. ${item.name}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Gap(AppSpacing.xs),
          if (!editing)
            Text(
              l10n.routineExerciseMeta(item.sets, item.reps, item.restSeconds),
            )
          else ...[
            Text(l10n.routineExerciseMeta(item.sets, item.reps, item.restSeconds)),
            Row(
              children: [
                IconButton(
                  tooltip: l10n.decreaseSets,
                  onPressed: item.sets > 1
                      ? () => onChanged(item.copyWith(sets: item.sets - 1))
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  tooltip: l10n.increaseSets,
                  onPressed: () => onChanged(item.copyWith(sets: item.sets + 1)),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
          if (item.notes != null && item.notes!.isNotEmpty) Text(item.notes!),
        ],
      ),
    );
  }
}
