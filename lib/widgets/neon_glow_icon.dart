import 'package:flutter/material.dart';

/// An icon with a pulsing neon glow effect behind it.
class NeonGlowIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double glowRadius;

  const NeonGlowIcon({
    Key? key,
    required this.icon,
    required this.color,
    this.size = 28,
    this.glowRadius = 16,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: glowRadius,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(icon, color: color, size: size),
    );
  }
}
