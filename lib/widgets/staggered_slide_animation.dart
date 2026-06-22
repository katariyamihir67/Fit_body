import 'package:flutter/material.dart';

/// Wraps a child with a staggered slide-up + fade-in entrance animation.
/// Use `index` to offset the delay for list items.
class StaggeredSlideAnimation extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration duration;
  final Offset beginOffset;

  const StaggeredSlideAnimation({
    Key? key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 500),
    this.beginOffset = const Offset(0, 0.15),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: duration.inMilliseconds + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(
              beginOffset.dx * 50 * (1 - value),
              beginOffset.dy * 50 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
