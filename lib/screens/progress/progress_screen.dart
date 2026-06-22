import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/workout_service.dart';
import '../../data/dummy_data.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/staggered_slide_animation.dart';
import '../../widgets/progress_ring_3d.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with SingleTickerProviderStateMixin {
  final _authService = AuthService();
  final _workoutService = WorkoutService();
  double _userWeight = 0.0;
  List<CompletedWorkout> _history = [];
  bool _isLoading = true;
  late AnimationController _barAnimController;

  @override
  void initState() {
    super.initState();
    _barAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _loadProgressData();
  }

  @override
  void dispose() {
    _barAnimController.dispose();
    super.dispose();
  }

  void _loadProgressData() async {
    final profile = await _authService.getUserProfile();
    final history = await _workoutService.getWorkoutHistory();

    if (mounted) {
      setState(() {
        _userWeight = (profile?['weight'] ?? DummyData.currentUser.weight).toDouble();
        _history = history;
        _isLoading = false;
      });
      _barAnimController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    final now = DateTime.now();
    List<int> weeklyCals = List.filled(7, 0);
    for (var w in _history) {
      if (w.date.isAfter(now.subtract(const Duration(days: 7)))) {
        final dayIndex = w.date.weekday - 1;
        weeklyCals[dayIndex] += w.calories;
      }
    }
    final maxCals = weeklyCals.reduce((curr, next) => curr > next ? curr : next);
    final totalWeekCals = weeklyCals.fold(0, (sum, c) => sum + c);
    final weeklyGoal = 3000;
    final weeklyProgress = totalWeekCals / weeklyGoal;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StaggeredSlideAnimation(
              index: 0,
              child: Text('Progress', style: Theme.of(context).textTheme.displayMedium),
            ),
            const SizedBox(height: 24),

            // Weekly ring + bars
            StaggeredSlideAnimation(
              index: 1,
              child: GlassContainer(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Weekly Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$totalWeekCals kcal',
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 130,
                      child: AnimatedBuilder(
                        animation: _barAnimController,
                        builder: (context, _) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _buildBar('Mon', _getPercentage(weeklyCals[0], maxCals), isToday: now.weekday == 1),
                              _buildBar('Tue', _getPercentage(weeklyCals[1], maxCals), isToday: now.weekday == 2),
                              _buildBar('Wed', _getPercentage(weeklyCals[2], maxCals), isToday: now.weekday == 3),
                              _buildBar('Thu', _getPercentage(weeklyCals[3], maxCals), isToday: now.weekday == 4),
                              _buildBar('Fri', _getPercentage(weeklyCals[4], maxCals), isToday: now.weekday == 5),
                              _buildBar('Sat', _getPercentage(weeklyCals[5], maxCals), isToday: now.weekday == 6),
                              _buildBar('Sun', _getPercentage(weeklyCals[6], maxCals), isToday: now.weekday == 7),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Weekly goal ring
            StaggeredSlideAnimation(
              index: 2,
              child: GlassContainer(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    ProgressRing3D(
                      progress: weeklyProgress,
                      size: 90,
                      strokeWidth: 10,
                      color: weeklyProgress >= 1.0 ? AppColors.success : AppColors.primary,
                      child: Text(
                        '${(weeklyProgress * 100).clamp(0, 100).toInt()}%',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Weekly Goal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(
                            '$totalWeekCals / $weeklyGoal kcal burned',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: weeklyProgress.clamp(0.0, 1.0),
                              backgroundColor: AppColors.surfaceHighlight,
                              color: AppColors.primary,
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Weight Progress
            StaggeredSlideAnimation(
              index: 3,
              child: GlassContainer(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Current Weight', style: TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Text(
                            '${_userWeight.toStringAsFixed(1)} kg',
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(color: AppColors.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.arrow_downward, color: AppColors.success, size: 16),
                          SizedBox(width: 4),
                          Text('On Track', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Workout History
            StaggeredSlideAnimation(
              index: 4,
              child: const Text('Recent History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            if (_history.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No completed workouts yet.', style: TextStyle(color: AppColors.textSecondary)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _history.length > 5 ? 5 : _history.length,
                itemBuilder: (context, index) {
                  final w = _history[index];
                  final daysAgo = now.difference(w.date).inDays;
                  final timeStr = daysAgo == 0 ? 'Today' : (daysAgo == 1 ? 'Yesterday' : '$daysAgo days ago');
                  return StaggeredSlideAnimation(
                    index: index + 5,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: GlassContainer(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(w.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 3),
                                  Text('$timeStr • ${w.durationMins} Min', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                ],
                              ),
                            ),
                            Text(
                              '${w.calories} kcal',
                              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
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

  double _getPercentage(int val, int max) {
    if (max == 0) return 0.0;
    return (val / max) * 100.0;
  }

  Widget _buildBar(String day, double heightPercentage, {bool isToday = false}) {
    final animatedHeight = (heightPercentage.clamp(5.0, 100.0)) * _barAnimController.value;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 28,
          height: animatedHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: isToday
                  ? [AppColors.primary, AppColors.primary.withValues(alpha: 0.5)]
                  : [AppColors.surfaceLight, AppColors.surfaceHighlight],
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: isToday
                ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8)]
                : [],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: TextStyle(
            color: isToday ? AppColors.primary : AppColors.textSecondary,
            fontSize: 11,
            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
