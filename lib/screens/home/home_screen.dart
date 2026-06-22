import 'package:flutter/material.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../data/dummy_data.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/workout_card.dart';
import '../../widgets/hero_workout_card.dart';
import '../../widgets/staggered_slide_animation.dart';

import '../workout/workout_detail_screen.dart';
import '../../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Agent';
  String? _profileImagePath;
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final profile = await _authService.getUserProfile();
    if (mounted) {
      setState(() {
        _userName = (profile?['name'] ?? 'Agent').split(' ')[0];
        _profileImagePath = profile?['profileImagePath'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          // Depth background glow
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accentPurple.withValues(alpha: 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main content
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                StaggeredSlideAnimation(
                  index: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, $_userName!',
                              style: Theme.of(context).textTheme.displayMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Ready for today\'s workout?',
                              style: TextStyle(color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.surfaceHighlight,
                          backgroundImage: _profileImagePath != null
                              ? FileImage(File(_profileImagePath!))
                              : NetworkImage(DummyData.currentUser.avatarUrl) as ImageProvider,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Hero workout card
                StaggeredSlideAnimation(
                  index: 1,
                  child: HeroWorkoutCard(
                    workout: DummyData.popularWorkouts.first,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorkoutDetailScreen(
                            workout: DummyData.popularWorkouts.first,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),

                // Stats Row
                StaggeredSlideAnimation(
                  index: 2,
                  child: const Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Calories',
                          value: '1,240',
                          icon: Icons.local_fire_department,
                          color: AppColors.secondary,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Time',
                          value: '45m',
                          icon: Icons.timer,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Heart Rate',
                          value: '110',
                          icon: Icons.favorite,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Workout Categories
                StaggeredSlideAnimation(
                  index: 3,
                  child: SectionHeader(
                    title: 'Categories',
                  ),
                ),
                const SizedBox(height: 16),
                StaggeredSlideAnimation(
                  index: 4,
                  child: SizedBox(
                    height: 80,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildCategoryChip('💪', 'Strength', AppColors.primary),
                        _buildCategoryChip('🔥', 'Cardio', AppColors.secondary),
                        _buildCategoryChip('🧘', 'Yoga', AppColors.accentPurple),
                        _buildCategoryChip('⚡', 'HIIT', AppColors.accentBlue),
                        _buildCategoryChip('🏃', 'Running', AppColors.warning),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Popular Workouts
                StaggeredSlideAnimation(
                  index: 5,
                  child: SectionHeader(
                    title: 'Popular Workouts',
                    onSeeAll: () {
                      context.read<AppState>().setIndex(1);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: DummyData.popularWorkouts.length > 4 ? 4 : DummyData.popularWorkouts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final workout = DummyData.popularWorkouts[index];
                    return StaggeredSlideAnimation(
                      index: index + 6,
                      child: WorkoutCard(
                        workout: workout,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => WorkoutDetailScreen(workout: workout),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String emoji, String label, Color color) {
    return GestureDetector(
      onTap: () {
        context.read<AppState>().setIndex(1);
      },
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
