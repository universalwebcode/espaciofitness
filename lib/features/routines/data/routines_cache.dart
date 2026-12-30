import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/routine_models.dart';

class RoutinesCache {
  RoutinesCache(this._prefs);

  final SharedPreferences _prefs;

  String _key(String gymId) => 'routines_cache_$gymId';

  List<GymRoutineSummary>? read(String gymId) {
    final String? raw = _prefs.getString(_key(gymId));
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List<dynamic>) {
      return null;
    }
    return decoded
        .map(
          (dynamic item) =>
              GymRoutineSummary.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<void> write(String gymId, List<GymRoutineSummary> routines) {
    return _prefs.setString(
      _key(gymId),
      jsonEncode(routines.map((GymRoutineSummary item) => item.toJson()).toList()),
    );
  }
}
