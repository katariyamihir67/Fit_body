import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/floating_element.dart';
import '../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Track Your\nWorkout',
      'subtitle': 'Keep track of your daily workouts and achieve your fitness goals with smart analytics.',
      'image': 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=800&q=80',
      'icon': Icons.fitness_center,
      'iconColor': AppColors.primary,
    },
    {
      'title': 'Stay Healthy\n& Strong',
      'subtitle': 'Get personalized nutrition plans and meal tracking for a powerful, healthy lifestyle.',
      'image': 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800&q=80',
      'icon': Icons.favorite,
      'iconColor': AppColors.secondary,
    },
    {
      'title': 'Reach Your\nGoals',
      'subtitle': 'Monitor your progress over time and push your limits every single day with 3D insights.',
      'image': 'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=800&q=80',
      'icon': Icons.emoji_events,
      'iconColor': AppColors.warning,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) {
              return _buildPage(
                _onboardingData[index]['title']!,
                _onboardingData[index]['subtitle']!,
                _onboardingData[index]['image']!,
                _onboardingData[index]['icon'] as IconData,
                _onboardingData[index]['iconColor'] as Color,
              );
            },
          ),
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Column(
              children: [
                // Animated dot indicator with glow
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _onboardingData.length,
                    (index) => _buildDot(index: index),
                  ),
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: _currentPage == _onboardingData.length - 1
                      ? 'Get Started'
                      : 'Next',
                  onPressed: () {
                    if (_currentPage == _onboardingData.length - 1) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOutCubic,
                      );
                    }
                  },
                ),
                if (_currentPage != _onboardingData.length - 1) ...[
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ]
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPage(
    String title,
    String subtitle,
    String imageUrl,
    IconData icon,
    Color iconColor,
  ) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background image with gradient
        Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.surface,
            child: const Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                color: AppColors.primary,
                size: 64,
              ),
            ),
          ),
        ),
        // Multi-layer gradient for depth
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.3, 0.6, 1.0],
              colors: [
                AppColors.background.withValues(alpha: 0.3),
                AppColors.background.withValues(alpha: 0.5),
                AppColors.background.withValues(alpha: 0.85),
                AppColors.background,
              ],
            ),
          ),
        ),

        // Floating icons
        Positioned(
          top: 100,
          right: 30,
          child: FloatingElement(
            amplitude: 10,
            startPhase: 0.5,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withValues(alpha: 0.2),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Icon(icon, color: iconColor.withValues(alpha: 0.3), size: 40),
            ),
          ),
        ),
        Positioned(
          top: 200,
          left: 20,
          child: FloatingElement(
            amplitude: 8,
            startPhase: 2,
            duration: const Duration(seconds: 4),
            child: Icon(Icons.water_drop, color: AppColors.accentBlue.withValues(alpha: 0.2), size: 28),
          ),
        ),

        // Content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(flex: 3),
              // Glassmorphism text panel
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.glassFill,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 160), // Space for bottom controls
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDot({required int index}) {
    final isActive = _currentPage == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: isActive ? 28 : 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(4),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.5),
                  blurRadius: 8,
                ),
              ]
            : [],
      ),
    );
  }
}
