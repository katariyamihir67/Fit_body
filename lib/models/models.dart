class User {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final double weight;
  final double height;
  final String goal;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.weight,
    required this.height,
    required this.goal,
  });
}

class Exercise {
  final String id;
  final String title;
  final String imageUrl;
  final int sets;
  final int reps;
  final String durationStr;
  final String targetMuscle;

  Exercise({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.sets,
    required this.reps,
    required this.durationStr,
    this.targetMuscle = '',
  });
}

class Workout {
  final String id;
  final String title;
  final String imageUrl;
  final String durationStr;
  final int calories;
  final String level;
  final String category;
  final List<Exercise> exercises;
  final String description;
  final List<String> targetMuscles;

  Workout({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.durationStr,
    required this.calories,
    required this.level,
    required this.category,
    required this.exercises,
    this.description = '',
    this.targetMuscles = const [],
  });
}

class Meal {
  final String id;
  final String title;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String imageUrl;

  Meal({
    required this.id,
    required this.title,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.imageUrl,
  });
}
