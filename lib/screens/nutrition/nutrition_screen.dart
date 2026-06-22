import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/nutrition_service.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/progress_ring_3d.dart';
import '../../widgets/staggered_slide_animation.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({Key? key}) : super(key: key);

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final _nutritionService = NutritionService();
  List<Meal> _todayMeals = [];
  int _totalCalories = 0;
  final int _calorieGoal = 2200;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  void _loadMeals() async {
    final meals = await _nutritionService.getTodayMeals();
    if (mounted) {
      setState(() {
        _todayMeals = meals;
        _totalCalories = meals.fold(0, (sum, meal) => sum + meal.calories);
      });
    }
  }

  void _showAddMealDialog() {
    final titleController = TextEditingController();
    final caloriesController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Add Meal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Meal Name',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: caloriesController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Calories',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final cals = int.tryParse(caloriesController.text.trim()) ?? 0;
              if (title.isNotEmpty && cals > 0) {
                await _nutritionService.addMeal(Meal(
                  title: title,
                  calories: cals,
                  imageUrl: 'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&q=80&w=200',
                ));
                _loadMeals();
                if (mounted) Navigator.of(context).pop();
              }
            },
            child: const Text('Add', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalCalories / _calorieGoal;
    final isOver = progress > 1.0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StaggeredSlideAnimation(
              index: 0,
              child: Text('Nutrition', style: Theme.of(context).textTheme.displayMedium),
            ),
            const SizedBox(height: 24),

            // 3D Calorie Ring
            StaggeredSlideAnimation(
              index: 1,
              child: Center(
                child: ProgressRing3D(
                  progress: progress > 1.0 ? 1.0 : progress,
                  size: 200,
                  strokeWidth: 14,
                  color: isOver ? AppColors.error : AppColors.primary,
                  glowColor: isOver ? AppColors.error : AppColors.primary,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        color: isOver ? AppColors.error : AppColors.secondary,
                        size: 28,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_totalCalories',
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '/ $_calorieGoal kcal',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Macros in glass cards
            StaggeredSlideAnimation(
              index: 2,
              child: Row(
                children: [
                  Expanded(child: _buildMacroCard('Protein', '${(_totalCalories * 0.3 / 4).round()}g', AppColors.accentBlue, progress)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildMacroCard('Carbs', '${(_totalCalories * 0.4 / 4).round()}g', AppColors.warning, progress)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildMacroCard('Fats', '${(_totalCalories * 0.3 / 9).round()}g', AppColors.error, progress)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Today's Meals
            StaggeredSlideAnimation(
              index: 3,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text("Today's Meals",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: _showAddMealDialog,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: const Icon(Icons.add, color: AppColors.primary, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_todayMeals.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    'No meals added today.\nTap the + button to log a meal!',
                    style: TextStyle(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _todayMeals.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final meal = _todayMeals[index];
                  return StaggeredSlideAnimation(
                    index: index + 4,
                    child: GlassContainer(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              image: DecorationImage(
                                image: NetworkImage(meal.imageUrl),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(meal.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                const SizedBox(height: 4),
                                Text('${meal.calories} kcal', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroCard(String title, String value, Color color, double progress) {
    return GlassContainer(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress > 1.0 ? 1.0 : progress,
              backgroundColor: AppColors.surfaceHighlight,
              color: color,
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }
}
