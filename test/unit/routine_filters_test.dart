import 'package:espacio_fitness/core/widgets/level_chip.dart';
import 'package:espacio_fitness/features/routines/domain/routine_filters.dart';
import 'package:espacio_fitness/features/routines/domain/routine_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime older = DateTime.utc(2026, 1, 1);
  final DateTime newer = DateTime.utc(2026, 6, 1);

  final List<GymRoutineSummary> routines = <GymRoutineSummary>[
    GymRoutineSummary(
      id: '1',
      gymId: 'gym-a',
      title: 'Fuerza base',
      description: 'Tren inferior',
      level: RoutineLevel.beginner,
      goal: 'fuerza',
      estimatedMinutes: 40,
      exerciseCount: 4,
      createdAt: older,
    ),
    GymRoutineSummary(
      id: '2',
      gymId: 'gym-a',
      title: 'Metcon',
      description: 'Circuito',
      level: RoutineLevel.advanced,
      goal: 'resistencia',
      estimatedMinutes: 55,
      exerciseCount: 6,
      createdAt: newer,
    ),
    GymRoutineSummary(
      id: '3',
      gymId: 'gym-a',
      title: 'Hipertrofia torso',
      level: RoutineLevel.intermediate,
      goal: 'hipertrofia',
      estimatedMinutes: 50,
      exerciseCount: 5,
      createdAt: newer,
    ),
  ];

  test('los filtros de nivel, objetivo, duracion y texto se combinan', () {
    final List<GymRoutineSummary> result = applyRoutineFilters(
      routines: routines,
      filters: const RoutineFilters(
        level: RoutineLevel.beginner,
        goal: 'fuerza',
        duration: DurationFilter.upTo40,
        query: 'base',
      ),
    );
    expect(result.map((GymRoutineSummary item) => item.id), <String>['1']);
  });

  test('si el socio definio su nivel, esas rutinas van primero', () {
    final List<GymRoutineSummary> result = applyRoutineFilters(
      routines: routines,
      filters: const RoutineFilters(),
      preferredLevel: RoutineLevel.advanced,
    );
    expect(result.first.id, '2');
  });
}
