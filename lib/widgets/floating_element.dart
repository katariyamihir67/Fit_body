import 'dart:math';
import 'package:flutter/material.dart';

/// A widget that continuously floats up and down with a sine-wave motion.
/// Used for decorative floating fitness icons.
class FloatingElement extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration duration;
  final double startPhase;

  const FloatingElement({
    Key? key,
    required this.child,
    this.amplitude = 10,
    this.duration = const Duration(seconds: 3),
    this.startPhase = 0,
  }) : super(key: key);

  @override
  State<FloatingElement> createState() => _FloatingElementState();
}

class _FloatingElementState extends State<FloatingElement>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dy = sin((_controller.value * 2 * pi) + widget.startPhase) *
            widget.amplitude;
        return Transform.translate(
          offset: Offset(0, dy),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
