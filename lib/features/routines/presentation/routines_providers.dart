import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_bootstrap.dart';
import '../../../core/providers/shared_preferences_provider.dart';
import '../../../core/widgets/level_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/routines_cache.dart';
import '../data/routines_repository.dart';
import '../domain/routine_filters.dart';
import '../domain/routine_models.dart';

part 'routines_providers.g.dart';

@Riverpod(keepAlive: true)
RoutinesRepository routinesRepository(Ref ref) {
  if (!isSupabaseReady) {
    throw StateError('Supabase no esta inicializado.');
  }
  return RoutinesRepository(Supabase.instance.client);
}

@Riverpod(keepAlive: true)
RoutinesCache routinesCache(Ref ref) {
  return RoutinesCache(ref.watch(sharedPreferencesProvider));
}

class RoutinesListState {
  const RoutinesListState({
    this.routines = const <GymRoutineSummary>[],
    this.filters = const RoutineFilters(),
    this.preferredLevel,
    this.isLoading = false,
    this.fromCache = false,
    this.errorMessage,
  });

  final List<GymRoutineSummary> routines;
  final RoutineFilters filters;
  final RoutineLevel? preferredLevel;
  final bool isLoading;
  final bool fromCache;
  final String? errorMessage;

  List<GymRoutineSummary> get visible => applyRoutineFilters(
    routines: routines,
    filters: filters,
    preferredLevel: preferredLevel,
  );

  RoutinesListState copyWith({
    List<GymRoutineSummary>? routines,
    RoutineFilters? filters,
    RoutineLevel? preferredLevel,
    bool clearPreferredLevel = false,
    bool? isLoading,
    bool? fromCache,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RoutinesListState(
      routines: routines ?? this.routines,
      filters: filters ?? this.filters,
      preferredLevel: clearPreferredLevel
          ? null
          : (preferredLevel ?? this.preferredLevel),
      isLoading: isLoading ?? this.isLoading,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

@riverpod
class RoutinesListController extends _$RoutinesListController {
  @override
  RoutinesListState build() {
    Future<void>.microtask(load);
    return const RoutinesListState(isLoading: true);
  }

  Future<void> load() async {
    final String? gymId = ref.read(authControllerProvider).activeGymId;
    final String? userId = ref.read(authControllerProvider).userId;
    if (gymId == null) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'No hay un gimnasio activo.',
      );
      return;
    }

    final List<GymRoutineSummary>? cached = ref.read(routinesCacheProvider).read(gymId);
    if (cached != null) {
      state = state.copyWith(
        routines: cached,
        isLoading: false,
        fromCache: true,
        clearError: true,
      );
    } else {
      state = state.copyWith(isLoading: true, clearError: true);
    }

    try {
      RoutineLevel? preferred;
      if (userId != null && isSupabaseReady) {
        final RoutineLevelValue level = await ref
            .read(routinesRepositoryProvider)
            .fetchTrainingLevel(userId);
        if (level.raw != null) {
          preferred = parseRoutineLevel(level.raw);
        }
      }
      final List<GymRoutineSummary> fresh = await ref
          .read(routinesRepositoryProvider)
          .fetchGymRoutines(gymId);
      await ref.read(routinesCacheProvider).write(gymId, fresh);
      state = state.copyWith(
        routines: fresh,
        preferredLevel: preferred,
        clearPreferredLevel: preferred == null,
        isLoading: false,
        fromCache: false,
        clearError: true,
      );
    } catch (error) {
      if (state.routines.isNotEmpty) {
        state = state.copyWith(
          isLoading: false,
          fromCache: true,
          errorMessage: 'Mostramos la ultima lista guardada. Revisa tu conexion.',
        );
        return;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'No pudimos cargar las rutinas.',
      );
    }
  }

  void setFilters(RoutineFilters filters) {
    state = state.copyWith(filters: filters);
  }
}
