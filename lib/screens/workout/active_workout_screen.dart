import 'dart:ui';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../core/theme/app_colors.dart';

import '../../services/workout_service.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  final Workout workout;

  const ActiveWorkoutScreen({Key? key, required this.workout}) : super(key: key);

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen>
    with TickerProviderStateMixin {
  final _workoutService = WorkoutService();
  int _currentExerciseIndex = 0;
  bool _isPlaying = false;
  bool _isLoading = true;
  late AnimationController _pulseController;
  late AnimationController _outerRingController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _outerRingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _pulseAnim = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
    _loadProgress();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _outerRingController.dispose();
    super.dispose();
  }

  void _loadProgress() async {
    final progress = await _workoutService.getWorkoutProgress(widget.workout.id);
    if (mounted) {
      setState(() {
        _currentExerciseIndex = progress < widget.workout.exercises.length ? progress : 0;
        _isLoading = false;
      });
    }
  }

  void _nextExercise() async {
    if (_currentExerciseIndex < widget.workout.exercises.length - 1) {
      setState(() {
        _currentExerciseIndex++;
      });
      await _workoutService.saveWorkoutProgress(widget.workout.id, _currentExerciseIndex);
    } else {
      await _workoutService.clearWorkoutProgress(widget.workout.id);
      await _workoutService.logCompletedWorkout(CompletedWorkout(
        title: widget.workout.title,
        calories: widget.workout.calories,
        durationMins: int.tryParse(widget.workout.durationStr.split(' ')[0]) ?? 0,
        date: DateTime.now(),
      ));

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.emoji_events, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                const Text('Complete!', style: TextStyle(color: AppColors.primary)),
              ],
            ),
            content: Text('You burned ${widget.workout.calories} kcal. Great job!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Done', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      }
    }
  }

  void _previousExercise() async {
    if (_currentExerciseIndex > 0) {
      setState(() {
        _currentExerciseIndex--;
      });
      await _workoutService.saveWorkoutProgress(widget.workout.id, _currentExerciseIndex);
    }
  }

  IconData _getExerciseIcon(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('push') || lower.contains('press') || lower.contains('bench')) return Icons.fitness_center;
    if (lower.contains('squat') || lower.contains('leg') || lower.contains('lunge') || lower.contains('calf')) return Icons.directions_walk;
    if (lower.contains('run') || lower.contains('jog') || lower.contains('cardio') || lower.contains('high knee') || lower.contains('rope')) return Icons.directions_run;
    if (lower.contains('yoga') || lower.contains('stretch') || lower.contains('dog') || lower.contains('warrior') || lower.contains('pose') || lower.contains('cat') || lower.contains('hip')) return Icons.self_improvement;
    if (lower.contains('curl') || lower.contains('row') || lower.contains('pull') || lower.contains('deadlift') || lower.contains('dip')) return Icons.fitness_center;
    if (lower.contains('jump') || lower.contains('jack') || lower.contains('box')) return Icons.sports_martial_arts;
    if (lower.contains('burpee') || lower.contains('climber')) return Icons.sports_gymnastics;
    if (lower.contains('plank') || lower.contains('crunch') || lower.contains('twist') || lower.contains('raise') || lower.contains('bug') || lower.contains('bicycle') || lower.contains('bridge')) return Icons.accessibility_new;
    return Icons.fitness_center;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary)));
    }

    final currentExercise = widget.workout.exercises[_currentExerciseIndex];
    final progress = (_currentExerciseIndex + 1) / widget.workout.exercises.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          '${_currentExerciseIndex + 1} / ${widget.workout.exercises.length}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: const Icon(Icons.close, color: Colors.white, size: 20),
          ),
        ),
      ),
      body: Column(
        children: [
          // Exercise Visualization
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.surface,
                    AppColors.primary.withValues(alpha: 0.03),
                    AppColors.background,
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Double ring pulse animation
                  AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer glow ring
                          AnimatedBuilder(
                            animation: _outerRingController,
                            builder: (context, _) {
                              return Transform.scale(
                                scale: _isPlaying ? 1.0 + (_outerRingController.value * 0.06) : 1.0,
                                child: Container(
                                  width: 190,
                                  height: 190,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.primary.withValues(alpha: _isPlaying ? 0.15 : 0.05),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          // Main circle
                          Transform.scale(
                            scale: _isPlaying ? _pulseAnim.value : 1.0,
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withValues(alpha: 0.08),
                                border: Border.all(
                                  color: _isPlaying
                                      ? AppColors.primary.withValues(alpha: _pulseAnim.value)
                                      : AppColors.primary.withValues(alpha: 0.25),
                                  width: 2.5,
                                ),
                                boxShadow: _isPlaying
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary.withValues(alpha: 0.25),
                                          blurRadius: 35,
                                          spreadRadius: 5,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Icon(
                                _getExerciseIcon(currentExercise.title),
                                size: 60,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Info chips
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildInfoChip(Icons.repeat, '${currentExercise.sets} Sets'),
                      const SizedBox(width: 12),
                      _buildInfoChip(Icons.numbers, '${currentExercise.reps} Reps'),
                      const SizedBox(width: 12),
                      _buildInfoChip(Icons.timer_outlined, currentExercise.durationStr),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Progress bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.surfaceHighlight,
                        color: AppColors.primary,
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).toInt()}% Complete',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),

          // Exercise Info & Controls
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                border: Border(
                  top: BorderSide(color: AppColors.glassBorder, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentExercise.title,
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${currentExercise.durationStr} • ${currentExercise.reps} Reps',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
                  ),
                  const Spacer(),

                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: _previousExercise,
                        icon: const Icon(Icons.skip_previous, size: 40),
                        color: _currentExerciseIndex > 0 ? Colors.white : AppColors.surfaceHighlight,
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isPlaying = !_isPlaying;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.4),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 36,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _nextExercise,
                        icon: const Icon(Icons.skip_next, size: 40),
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.glassFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
