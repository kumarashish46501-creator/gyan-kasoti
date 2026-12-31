import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _FloatingShapesPainter(_controller.value),
                  );
                },
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _FloatingShapesPainter extends CustomPainter {
  final double t;

  _FloatingShapesPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final angle = t * 2 * pi;

    final bubbles = [
      (0.12, 0.14, 70.0, 14.0, 0.10, Colors.white),
      (0.88, 0.10, 95.0, 18.0, 0.08, AppTheme.sunnyYellow),
      (0.80, 0.50, 62.0, 12.0, 0.08, Colors.white),
      (0.10, 0.65, 88.0, 16.0, 0.09, AppTheme.skyBlue),
      (0.55, 0.90, 110.0, 20.0, 0.07, Colors.white),
      (0.25, 0.38, 30.0, 10.0, 0.12, AppTheme.sunnyYellow),
      (0.72, 0.80, 38.0, 12.0, 0.10, AppTheme.skyBlue),
    ];

    for (var i = 0; i < bubbles.length; i++) {
      final (rx, ry, radius, drift, opacity, color) = bubbles[i];
      final dx = sin(angle + i * 1.1) * drift;
      final dy = cos(angle + i * 0.9) * drift;
      paint.color = color.withOpacity(opacity);
      canvas.drawCircle(
        Offset(size.width * rx + dx, size.height * ry + dy),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingShapesPainter oldDelegate) =>
      oldDelegate.t != t;
}
