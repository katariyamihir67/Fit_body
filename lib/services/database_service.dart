import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../data/dummy_data.dart';

class DatabaseService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  /// Seeds the Firestore database with initial workout data if it's empty.
  Future<void> seedDatabaseIfEmpty() async {
    try {
      final snapshot = await _firestore.collection('workouts').limit(1).get();
      if (snapshot.docs.isNotEmpty) return;

      debugPrint("Seeding Firestore with initial workout data...");
      final batch = _firestore.batch();

      for (var workout in DummyData.popularWorkouts) {
        final workoutRef = _firestore.collection('workouts').doc(workout.id);
        batch.set(workoutRef, {
          'title': workout.title,
          'description': workout.description,
          'imageUrl': workout.imageUrl,
          'durationStr': workout.durationStr,
          'calories': workout.calories,
          'level': workout.level,
          'category': workout.category,
          'targetMuscles': workout.targetMuscles,
        });

        // Add exercises as a sub-collection
        for (var exercise in workout.exercises) {
          final exerciseRef = workoutRef.collection('exercises').doc(exercise.id);
          batch.set(exerciseRef, {
            'title': exercise.title,
            'imageUrl': exercise.imageUrl,
            'sets': exercise.sets,
            'reps': exercise.reps,
            'durationStr': exercise.durationStr,
            'targetMuscle': exercise.targetMuscle,
          });
        }
      }

      await batch.commit();
      debugPrint("Seeding complete.");
    } catch (e) {
      debugPrint("Error seeding database: $e");
    }
  }

  // Get Workouts (Simple list for Home/List screens)
  Future<List<Workout>> getWorkouts() async {
    try {
      final snapshot = await _firestore.collection('workouts').get();
      if (snapshot.docs.isEmpty) {
        return DummyData.popularWorkouts;
      }
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Workout(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          durationStr: data['durationStr'] ?? '',
          calories: data['calories'] ?? 0,
          level: data['level'] ?? '',
          category: data['category'] ?? '',
          targetMuscles: List<String>.from(data['targetMuscles'] ?? []),
          exercises: [], // Fetched on demand in detail screen
        );
      }).toList();
    } catch (e) {
      return DummyData.popularWorkouts;
    }
  }

  /// Fetches a full workout with its exercises
  Future<Workout> getWorkoutDetail(String workoutId) async {
    try {
      final doc = await _firestore.collection('workouts').doc(workoutId).get();
      final data = doc.data();
      if (data == null) throw Exception("Workout not found");

      final exercisesSnapshot = await _firestore
          .collection('workouts')
          .doc(workoutId)
          .collection('exercises')
          .get();

      final exercises = exercisesSnapshot.docs.map((eDoc) {
        final eData = eDoc.data();
        return Exercise(
          id: eDoc.id,
          title: eData['title'] ?? '',
          imageUrl: eData['imageUrl'] ?? '',
          sets: eData['sets'] ?? 0,
          reps: eData['reps'] ?? 0,
          durationStr: eData['durationStr'] ?? '',
          targetMuscle: eData['targetMuscle'] ?? '',
        );
      }).toList();

      return Workout(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        imageUrl: data['imageUrl'] ?? '',
        durationStr: data['durationStr'] ?? '',
        calories: data['calories'] ?? 0,
        level: data['level'] ?? '',
        category: data['category'] ?? '',
        targetMuscles: List<String>.from(data['targetMuscles'] ?? []),
        exercises: exercises,
      );
    } catch (e) {
      // Fallback to dummy data search
      return DummyData.popularWorkouts.firstWhere((w) => w.id == workoutId);
    }
  }

  // Get User Progress Data
  Future<Map<String, dynamic>> getUserProgress(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).collection('data').doc('progress').get();
      return doc.data() ?? {};
    } catch (e) {
      return {};
    }
  }
}
