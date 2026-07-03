import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// The living backdrop of every screen: soft aurora blobs of warm and cool
/// light drifting slowly across the dark canvas.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: BrewColors.ink),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _AuroraPainter(_controller.value),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;

    void blob(Color color, Offset center, double radius) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    blob(
      BrewColors.violet.withValues(alpha: 0.16),
      Offset(
        size.width * (0.18 + 0.10 * math.sin(angle)),
        size.height * (0.12 + 0.06 * math.cos(angle * 1.3)),
      ),
      size.width * 0.75,
    );
    blob(
      BrewColors.amber.withValues(alpha: 0.10),
      Offset(
        size.width * (0.88 + 0.08 * math.cos(angle * 0.8)),
        size.height * (0.30 + 0.08 * math.sin(angle * 1.1)),
      ),
      size.width * 0.65,
    );
    blob(
      BrewColors.blue.withValues(alpha: 0.08),
      Offset(
        size.width * (0.45 + 0.12 * math.sin(angle * 0.6 + 2)),
        size.height * (0.92 + 0.05 * math.cos(angle + 1)),
      ),
      size.width * 0.8,
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) => oldDelegate.t != t;
}
