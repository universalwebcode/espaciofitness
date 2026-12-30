import '../../../core/widgets/level_chip.dart';
import 'routine_models.dart';

enum DurationFilter { all, upTo40, from41To50, from51To60, over60 }

class RoutineFilters {
  const RoutineFilters({
    this.level,
    this.goal,
    this.duration = DurationFilter.all,
    this.query = '',
  });

  final RoutineLevel? level;
  final String? goal;
  final DurationFilter duration;
  final String query;

  RoutineFilters copyWith({
    RoutineLevel? level,
    bool clearLevel = false,
    String? goal,
    bool clearGoal = false,
    DurationFilter? duration,
    String? query,
  }) {
    return RoutineFilters(
      level: clearLevel ? null : (level ?? this.level),
      goal: clearGoal ? null : (goal ?? this.goal),
      duration: duration ?? this.duration,
      query: query ?? this.query,
    );
  }
}

const List<String> kRoutineGoals = <String>[
  'fuerza',
  'hipertrofia',
  'resistencia',
  'perdida de grasa',
];

List<GymRoutineSummary> applyRoutineFilters({
  required List<GymRoutineSummary> routines,
  required RoutineFilters filters,
  RoutineLevel? preferredLevel,
}) {
  final String needle = filters.query.trim().toLowerCase();
  final List<GymRoutineSummary> filtered = routines.where((GymRoutineSummary item) {
    if (filters.level != null && item.level != filters.level) {
      return false;
    }
    if (filters.goal != null &&
        (item.goal ?? '').toLowerCase() != filters.goal!.toLowerCase()) {
      return false;
    }
    if (!_matchesDuration(item.estimatedMinutes, filters.duration)) {
      return false;
    }
    if (needle.isEmpty) {
      return true;
    }
    final String haystack =
        '${item.title} ${item.description ?? ''} ${item.goal ?? ''}'
            .toLowerCase();
    return haystack.contains(needle);
  }).toList();

  filtered.sort((GymRoutineSummary a, GymRoutineSummary b) {
    if (preferredLevel != null) {
      final int aRank = a.level == preferredLevel ? 0 : 1;
      final int bRank = b.level == preferredLevel ? 0 : 1;
      if (aRank != bRank) {
        return aRank.compareTo(bRank);
      }
    }
    return b.createdAt.compareTo(a.createdAt);
  });
  return filtered;
}

bool _matchesDuration(int? minutes, DurationFilter filter) {
  if (filter == DurationFilter.all) {
    return true;
  }
  if (minutes == null) {
    return false;
  }
  return switch (filter) {
    DurationFilter.all => true,
    DurationFilter.upTo40 => minutes <= 40,
    DurationFilter.from41To50 => minutes >= 41 && minutes <= 50,
    DurationFilter.from51To60 => minutes >= 51 && minutes <= 60,
    DurationFilter.over60 => minutes > 60,
  };
}
