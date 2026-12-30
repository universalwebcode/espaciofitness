import 'package:espacio_fitness/core/widgets/level_chip.dart';
import 'package:espacio_fitness/features/routines/domain/routine_filters.dart';
import 'package:espacio_fitness/features/routines/domain/routine_models.dart';
import 'package:espacio_fitness/features/routines/presentation/routines_providers.dart';

class StubRoutinesListController extends RoutinesListController {
  StubRoutinesListController(this._initial);

  final RoutinesListState _initial;

  @override
  RoutinesListState build() => _initial;

  @override
  Future<void> load() async {}

  @override
  void setFilters(RoutineFilters filters) {
    state = state.copyWith(filters: filters);
  }
}

RoutinesListState sampleRoutinesState() {
  return RoutinesListState(
    routines: <GymRoutineSummary>[
      GymRoutineSummary(
        id: 'r1',
        gymId: 'gym-a',
        title: 'Fuerza Norte',
        level: RoutineLevel.intermediate,
        goal: 'fuerza',
        estimatedMinutes: 50,
        exerciseCount: 3,
        createdAt: DateTime.utc(2026, 2, 1),
      ),
      GymRoutineSummary(
        id: 'r2',
        gymId: 'gym-a',
        title: 'Base principiante',
        level: RoutineLevel.beginner,
        goal: 'resistencia',
        estimatedMinutes: 40,
        exerciseCount: 3,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    ],
  );
}
