import 'package:flutter/material.dart';

class AppColors {
  // Deep Dark Premium Theme
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF141420);
  static const Color surfaceHighlight = Color(0xFF1E1E30);
  static const Color surfaceLight = Color(0xFF252540);

  // Primary Accents
  static const Color primary = Color(0xFFB2FF05); // Neon Green
  static const Color secondary = Color(0xFFFF6B35); // Premium Orange
  static const Color accentBlue = Color(0xFF00D4FF); // Electric Cyan
  static const Color accentPurple = Color(0xFFA855F7); // Vibrant Purple

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8A8AA0);

  // Status Colors
  static const Color success = Color(0xFF4ADE80);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFFBBF24);

  // Glass / Glow
  static const Color glassBorder = Color(0x30FFFFFF);
  static const Color glassFill = Color(0x12FFFFFF);

  /// Creates a neon glow BoxShadow for a given color
  static BoxShadow neonGlow(Color c, {double blur = 20, double spread = 0}) {
    return BoxShadow(
      color: c.withValues(alpha: 0.35),
      blurRadius: blur,
      spreadRadius: spread,
    );
  }

  /// Creates a subtle depth shadow
  static BoxShadow depthShadow({double blur = 16, double offset = 8}) {
    return BoxShadow(
      color: Colors.black.withValues(alpha: 0.4),
      blurRadius: blur,
      offset: Offset(0, offset),
    );
  }
}
