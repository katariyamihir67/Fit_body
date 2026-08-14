import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'home/home_screen.dart';
import 'workout/workout_list_screen.dart';
import 'progress/progress_screen.dart';
import 'nutrition/nutrition_screen.dart';
import 'profile/profile_screen.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/responsive_layout.dart';

class MainWrapper extends StatelessWidget {
  const MainWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Scaffold(
          body: ResponsiveLayout(
            mobile: _buildMobileLayout(appState),
            desktop: _buildDesktopLayout(appState),
          ),
        );
      },
    );
  }

  Widget _buildDesktopLayout(AppState appState) {
    return Row(
      children: [
        NavigationRail(
          backgroundColor: AppColors.surface,
          selectedIndex: appState.currentIndex,
          onDestinationSelected: (index) => appState.setIndex(index),
          labelType: NavigationRailLabelType.all,
          selectedLabelTextStyle: const TextStyle(color: AppColors.primary, fontSize: 12),
          unselectedLabelTextStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          selectedIconTheme: const IconThemeData(color: AppColors.primary),
          unselectedIconTheme: const IconThemeData(color: AppColors.textSecondary),
          destinations: [
            _buildRailItem(Icons.home_outlined, Icons.home, 'Home'),
            _buildRailItem(Icons.fitness_center_outlined, Icons.fitness_center, 'Workouts'),
            _buildRailItem(Icons.bar_chart_outlined, Icons.bar_chart, 'Progress'),
            _buildRailItem(Icons.restaurant_outlined, Icons.restaurant, 'Nutrition'),
            _buildRailItem(Icons.person_outline, Icons.person, 'Profile'),
          ],
        ),
        const VerticalDivider(thickness: 1, width: 1, color: AppColors.glassBorder),
        Expanded(child: _buildBody(appState.currentIndex)),
      ],
    );
  }

  Widget _buildMobileLayout(AppState appState) {
    return Stack(
      children: [
        _buildBody(appState.currentIndex),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.glassBorder, width: 1),
                  ),
                  child: BottomNavigationBar(
                    currentIndex: appState.currentIndex,
                    onTap: (index) => appState.setIndex(index),
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    type: BottomNavigationBarType.fixed,
                    selectedItemColor: AppColors.primary,
                    unselectedItemColor: AppColors.textSecondary,
                    selectedFontSize: 11,
                    unselectedFontSize: 11,
                    items: [
                      _buildNavItem(Icons.home_outlined, Icons.home, 'Home', 0, appState.currentIndex),
                      _buildNavItem(Icons.fitness_center_outlined, Icons.fitness_center, 'Workouts', 1, appState.currentIndex),
                      _buildNavItem(Icons.bar_chart_outlined, Icons.bar_chart, 'Progress', 2, appState.currentIndex),
                      _buildNavItem(Icons.restaurant_outlined, Icons.restaurant, 'Nutrition', 3, appState.currentIndex),
                      _buildNavItem(Icons.person_outline, Icons.person, 'Profile', 4, appState.currentIndex),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  NavigationRailDestination _buildRailItem(IconData icon, IconData activeIcon, String label) {
    return NavigationRailDestination(
      icon: Icon(icon),
      selectedIcon: Icon(activeIcon),
      label: Text(label),
    );
  }

  BottomNavigationBarItem _buildNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index,
    int current,
  ) {
    final isActive = index == current;
    return BottomNavigationBarItem(
      icon: Column(
        children: [
          Icon(icon, size: 24),
          if (isActive) ...[
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.6),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      activeIcon: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Icon(activeIcon, size: 24),
          ),
          const SizedBox(height: 4),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.6),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ],
      ),
      label: label,
    );
  }

  Widget _buildBody(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const WorkoutListScreen();
      case 2:
        return const ProgressScreen();
      case 3:
        return const NutritionScreen();
      case 4:
        return const ProfileScreen();
      default:
        return const HomeScreen();
    }
  }
}
