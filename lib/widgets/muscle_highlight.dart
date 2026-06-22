import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// A simple body silhouette with highlighted muscle groups.
/// Uses CustomPainter to draw a stylized human figure.
class MuscleHighlight extends StatelessWidget {
  final List<String> targetMuscles;
  final double size;

  const MuscleHighlight({
    Key? key,
    required this.targetMuscles,
    this.size = 200,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.2,
      child: CustomPaint(
        painter: _MuscleHighlightPainter(
          targetMuscles: targetMuscles,
        ),
      ),
    );
  }
}

class _MuscleHighlightPainter extends CustomPainter {
  final List<String> targetMuscles;

  _MuscleHighlightPainter({required this.targetMuscles});

  final _muscleMap = const {
    'Chest': Offset(0.5, 0.28),
    'Back': Offset(0.5, 0.32),
    'Shoulders': Offset(0.35, 0.22),
    'Arms': Offset(0.25, 0.38),
    'Core': Offset(0.5, 0.42),
    'Abs': Offset(0.5, 0.44),
    'Obliques': Offset(0.42, 0.43),
    'Lower Abs': Offset(0.5, 0.48),
    'Legs': Offset(0.43, 0.65),
    'Quads': Offset(0.43, 0.58),
    'Hamstrings': Offset(0.57, 0.62),
    'Glutes': Offset(0.5, 0.52),
    'Calves': Offset(0.43, 0.78),
    'Hips': Offset(0.42, 0.5),
    'Full Body': Offset(0.5, 0.4),
    'Flexibility': Offset(0.5, 0.35),
    'Cardio': Offset(0.5, 0.22),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = AppColors.surfaceHighlight
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw body silhouette
    final path = _buildBodyPath(size);
    canvas.drawPath(path, basePaint);
    canvas.drawPath(path, outlinePaint);

    // Highlight target muscles
    for (final muscle in targetMuscles) {
      final pos = _muscleMap[muscle];
      if (pos != null) {
        final center = Offset(pos.dx * size.width, pos.dy * size.height);
        final isFullBody = muscle == 'Full Body';
        final radius = isFullBody ? size.width * 0.15 : size.width * 0.08;

        // Glow
        final glowPaint = Paint()
          ..color = AppColors.primary.withValues(alpha: 0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
        canvas.drawCircle(center, radius * 1.5, glowPaint);

        // Highlight circle
        final highlightPaint = Paint()
          ..color = AppColors.primary.withValues(alpha: 0.4)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(center, radius, highlightPaint);

        // Inner dot
        final dotPaint = Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.fill;
        canvas.drawCircle(center, radius * 0.3, dotPaint);
      }
    }
  }

  Path _buildBodyPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    // Head
    path.addOval(Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.1),
      width: w * 0.16,
      height: w * 0.18,
    ));

    // Neck
    path.addRect(Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.18),
      width: w * 0.06,
      height: h * 0.04,
    ));

    // Torso
    path.moveTo(w * 0.35, h * 0.2);
    path.lineTo(w * 0.65, h * 0.2);
    path.lineTo(w * 0.62, h * 0.5);
    path.lineTo(w * 0.38, h * 0.5);
    path.close();

    // Left arm
    path.moveTo(w * 0.35, h * 0.2);
    path.lineTo(w * 0.2, h * 0.22);
    path.lineTo(w * 0.15, h * 0.42);
    path.lineTo(w * 0.22, h * 0.43);
    path.lineTo(w * 0.28, h * 0.25);
    path.lineTo(w * 0.35, h * 0.22);
    path.close();

    // Right arm
    path.moveTo(w * 0.65, h * 0.2);
    path.lineTo(w * 0.8, h * 0.22);
    path.lineTo(w * 0.85, h * 0.42);
    path.lineTo(w * 0.78, h * 0.43);
    path.lineTo(w * 0.72, h * 0.25);
    path.lineTo(w * 0.65, h * 0.22);
    path.close();

    // Left leg
    path.moveTo(w * 0.38, h * 0.5);
    path.lineTo(w * 0.32, h * 0.75);
    path.lineTo(w * 0.3, h * 0.92);
    path.lineTo(w * 0.38, h * 0.92);
    path.lineTo(w * 0.42, h * 0.75);
    path.lineTo(w * 0.48, h * 0.5);
    path.close();

    // Right leg
    path.moveTo(w * 0.52, h * 0.5);
    path.lineTo(w * 0.58, h * 0.75);
    path.lineTo(w * 0.62, h * 0.92);
    path.lineTo(w * 0.7, h * 0.92);
    path.lineTo(w * 0.68, h * 0.75);
    path.lineTo(w * 0.62, h * 0.5);
    path.close();

    return path;
  }

  @override
  bool shouldRepaint(covariant _MuscleHighlightPainter old) =>
      old.targetMuscles != targetMuscles;
}
