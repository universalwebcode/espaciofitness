import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../l10n/app_localizations.dart';
import '../data/routines_repository.dart';
import '../domain/routine_models.dart';
import 'routines_providers.dart';

class ExerciseDetailScreen extends ConsumerStatefulWidget {
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  ConsumerState<ExerciseDetailScreen> createState() =>
      _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends ConsumerState<ExerciseDetailScreen> {
  late Future<ExerciseDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<ExerciseDetail> _load() {
    return ref.read(routinesRepositoryProvider).fetchExercise(widget.exerciseId);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exerciseDetailTitle),
        leading: IconButton(
          tooltip: l10n.backAction,
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: FutureBuilder<ExerciseDetail>(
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
              message: snapshot.error is RoutinesException
                  ? snapshot.error.toString()
                  : l10n.errorMessage,
              onRetry: () => setState(() => _future = _load()),
            );
          }
          final ExerciseDetail exercise = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                exercise.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Gap(AppSpacing.sm),
              Text('${l10n.exerciseMuscleLabel}: ${exercise.muscleGroup}'),
              const Gap(AppSpacing.xs),
              Text(
                '${l10n.exerciseEquipmentLabel}: ${exercise.equipment ?? l10n.exerciseNoEquipment}',
              ),
              const Gap(AppSpacing.md),
              if (exercise.imageUrl != null && exercise.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    exercise.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Text(l10n.exerciseMediaError),
                  ),
                )
              else if (exercise.videoUrl != null && exercise.videoUrl!.isNotEmpty)
                SelectableText('${l10n.exerciseVideoLabel}: ${exercise.videoUrl}')
              else
                Text(l10n.exerciseNoMedia),
              if (exercise.imageUrl != null &&
                  exercise.videoUrl != null &&
                  exercise.videoUrl!.isNotEmpty) ...[
                const Gap(AppSpacing.sm),
                SelectableText('${l10n.exerciseVideoLabel}: ${exercise.videoUrl}'),
              ],
            ],
          );
        },
      ),
    );
  }
}
