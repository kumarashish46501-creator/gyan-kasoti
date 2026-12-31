import 'dart:math';
import 'package:flutter/material.dart';

class ConfettiOverlay extends StatefulWidget {
  final bool isActive;

  const ConfettiOverlay({super.key, required this.isActive});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    final rng = Random(42);
    const colors = [
      Color(0xFFFFC93C),
      Color(0xFFFF4D8D),
      Color(0xFF29B6F6),
      Color(0xFF22C55E),
      Color(0xFFFF8C42),
      Colors.white,
    ];

    _pieces = List.generate(48, (i) {
      return _ConfettiPiece(
        x: rng.nextDouble(),
        yOffset: rng.nextDouble(),
        speed: 0.4 + rng.nextDouble() * 0.7,
        size: 6 + rng.nextDouble() * 8,
        drift: (rng.nextDouble() - 0.5) * 0.14,
        rotationSpeed: (rng.nextDouble() - 0.5) * 6,
        color: colors[i % colors.length],
        isCircle: i % 3 == 0,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    if (widget.isActive) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _ConfettiPainter(_pieces, _controller.value),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  final double x;
  final double yOffset;
  final double speed;
  final double size;
  final double drift;
  final double rotationSpeed;
  final Color color;
  final bool isCircle;

  const _ConfettiPiece({
    required this.x,
    required this.yOffset,
    required this.speed,
    required this.size,
    required this.drift,
    required this.rotationSpeed,
    required this.color,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiPiece> pieces;
  final double progress;

  _ConfettiPainter(this.pieces, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in pieces) {
      final yNorm = (p.yOffset + progress * p.speed) % 1.15 - 0.08;
      final xNorm = p.x + sin(progress * 2 * pi + p.yOffset * 10) * p.drift;
      final dx = xNorm * size.width;
      final dy = yNorm * size.height;

      paint.color = p.color.withOpacity(0.9);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(progress * 2 * pi * p.rotationSpeed);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
