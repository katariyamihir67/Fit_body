import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/floating_element.dart';
import '../main_wrapper.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _ringController;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _textFade;
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: const Interval(0.0, 0.5, curve: Curves.easeOut)),
    );
    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: const Interval(0.0, 0.6, curve: Curves.elasticOut)),
    );
    _textFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: const Interval(0.4, 0.8, curve: Curves.easeOut)),
    );

    _logoController.forward();
    _routeUser();
  }

  void _routeUser() async {
    try {
      await Future.delayed(const Duration(seconds: 3));
      final isLoggedIn = await _authService.isLoggedIn();
      if (!mounted) return;

      if (isLoggedIn) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainWrapper()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    } catch (e) {
      debugPrint("Routing error: $e");
      // Fallback to onboarding if something goes wrong
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Deep gradient background layers
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.3),
                  radius: 1.2,
                  colors: [
                    Color(0xFF1A1A2E),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),
          // Secondary glow
          Positioned(
            bottom: -100,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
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

          // Floating decorative elements
          Positioned(
            top: 120,
            left: 30,
            child: FloatingElement(
              amplitude: 12,
              startPhase: 0,
              child: _GlowIcon(Icons.fitness_center, AppColors.primary, 0.15, 32),
            ),
          ),
          Positioned(
            top: 180,
            right: 40,
            child: FloatingElement(
              amplitude: 8,
              startPhase: 1.5,
              duration: Duration(seconds: 4),
              child: _GlowIcon(Icons.directions_run, AppColors.accentBlue, 0.12, 28),
            ),
          ),
          Positioned(
            bottom: 200,
            left: 50,
            child: FloatingElement(
              amplitude: 10,
              startPhase: 3,
              duration: Duration(seconds: 5),
              child: _GlowIcon(Icons.favorite, AppColors.secondary, 0.1, 24),
            ),
          ),
          Positioned(
            bottom: 280,
            right: 60,
            child: FloatingElement(
              amplitude: 14,
              startPhase: 2,
              child: _GlowIcon(Icons.water_drop, AppColors.accentPurple, 0.1, 22),
            ),
          ),

          // Center logo
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _logoFade.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: child,
                      ),
                    );
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Pulsing glow ring
                      AnimatedBuilder(
                        animation: _ringController,
                        builder: (context, _) {
                          final scale = 1.0 + sin(_ringController.value * 2 * pi) * 0.08;
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.3),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.2),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      // Inner ring
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.08),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.fitness_center,
                          size: 55,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // App name with stagger
                FadeTransition(
                  opacity: _textFade,
                  child: Column(
                    children: [
                      Text(
                        'FIT BODY',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              letterSpacing: 6,
                              color: AppColors.primary,
                              fontSize: 36,
                              shadows: [
                                Shadow(
                                  color: AppColors.primary.withValues(alpha: 0.5),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'YOUR PREMIUM FITNESS PARTNER',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small glowing icon used for decorative floating elements
class _GlowIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double opacity;
  final double size;

  const _GlowIcon(this.icon, this.color, this.opacity, this.size);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: opacity), blurRadius: 20),
        ],
      ),
      child: Icon(icon, color: color.withValues(alpha: opacity + 0.15), size: size),
    );
  }
}
