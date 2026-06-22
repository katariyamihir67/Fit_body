import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class Meal {
  final String title;
  final int calories;
  final String imageUrl;

  Meal({required this.title, required this.calories, required this.imageUrl});

  Map<String, dynamic> toJson() => {
    'title': title,
    'calories': calories,
    'imageUrl': imageUrl,
  };

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
    title: json['title'],
    calories: json['calories'],
    imageUrl: json['imageUrl'],
  );
}

class NutritionService {
  static final NutritionService _instance = NutritionService._internal();
  factory NutritionService() => _instance;
  NutritionService._internal();

  static const String _mealsKeyPrefix = 'meals_';
  final _authService = AuthService();

  Future<String?> _getUserKey() async {
    final email = await _authService.getCurrentUserEmail();
    if (email == null) return null;
    return '$_mealsKeyPrefix$email';
  }

  Future<List<Meal>> getTodayMeals() async {
    final key = await _getUserKey();
    if (key == null) return [];

    final prefs = await SharedPreferences.getInstance();
    final mealsString = prefs.getString(key);
    if (mealsString == null) return [];

    final List<dynamic> jsonList = jsonDecode(mealsString);
    return jsonList.map((m) => Meal.fromJson(m)).toList();
  }

  Future<void> addMeal(Meal meal) async {
    final key = await _getUserKey();
    if (key == null) return;

    final meals = await getTodayMeals();
    meals.add(meal);

    final prefs = await SharedPreferences.getInstance();
    final jsonList = meals.map((m) => m.toJson()).toList();
    await prefs.setString(key, jsonEncode(jsonList));
  }
}
