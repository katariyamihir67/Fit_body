import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class CompletedWorkout {
  final String title;
  final int calories;
  final int durationMins;
  final DateTime date;

  CompletedWorkout({
    required this.title,
    required this.calories,
    required this.durationMins,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'calories': calories,
    'durationMins': durationMins,
    'date': date.toIso8601String(),
  };

  factory CompletedWorkout.fromJson(Map<String, dynamic> json) => CompletedWorkout(
    title: json['title'],
    calories: json['calories'],
    durationMins: json['durationMins'],
    date: DateTime.parse(json['date']),
  );
}

class WorkoutService {
  static final WorkoutService _instance = WorkoutService._internal();
  factory WorkoutService() => _instance;
  WorkoutService._internal();

  static const String _progressKeyPrefix = 'workout_progress_';
  static const String _historyKeyPrefix = 'workout_history_';
  final _authService = AuthService();

  Future<String?> _getUserKey(String prefix) async {
    final email = await _authService.getCurrentUserEmail();
    if (email == null) return null;
    return '$prefix$email';
  }

  // --- Progress Tracking ---
  Future<void> saveWorkoutProgress(String workoutId, int exerciseIndex) async {
    final key = await _getUserKey(_progressKeyPrefix);
    if (key == null) return;

    final prefs = await SharedPreferences.getInstance();
    final progressString = prefs.getString(key);
    
    Map<String, dynamic> progressMap = {};
    if (progressString != null) {
      progressMap = jsonDecode(progressString);
    }
    
    progressMap[workoutId] = exerciseIndex;
    await prefs.setString(key, jsonEncode(progressMap));
  }

  Future<int> getWorkoutProgress(String workoutId) async {
    final key = await _getUserKey(_progressKeyPrefix);
    if (key == null) return 0;

    final prefs = await SharedPreferences.getInstance();
    final progressString = prefs.getString(key);
    
    if (progressString != null) {
      final progressMap = jsonDecode(progressString);
      return progressMap[workoutId] ?? 0;
    }
    return 0;
  }

  Future<void> clearWorkoutProgress(String workoutId) async {
    final key = await _getUserKey(_progressKeyPrefix);
    if (key == null) return;

    final prefs = await SharedPreferences.getInstance();
    final progressString = prefs.getString(key);
    
    if (progressString != null) {
      final progressMap = jsonDecode(progressString);
      progressMap.remove(workoutId);
      await prefs.setString(key, jsonEncode(progressMap));
    }
  }

  // --- History Logging ---
  Future<List<CompletedWorkout>> getWorkoutHistory() async {
    final key = await _getUserKey(_historyKeyPrefix);
    if (key == null) return [];

    final prefs = await SharedPreferences.getInstance();
    final historyString = prefs.getString(key);
    if (historyString == null) return [];

    final List<dynamic> jsonList = jsonDecode(historyString);
    return jsonList.map((w) => CompletedWorkout.fromJson(w)).toList();
  }

  Future<void> logCompletedWorkout(CompletedWorkout workout) async {
    final key = await _getUserKey(_historyKeyPrefix);
    if (key == null) return;

    final history = await getWorkoutHistory();
    history.insert(0, workout); // Add to top

    final prefs = await SharedPreferences.getInstance();
    final jsonList = history.map((w) => w.toJson()).toList();
    await prefs.setString(key, jsonEncode(jsonList));
  }
}
