import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// The Brew mark: a gradient coffee cup with animated steam wisps.
class BrewLogo extends StatefulWidget {
  const BrewLogo({super.key, this.size = 96});

  final double size;

  @override
  State<BrewLogo> createState() => _BrewLogoState();
}

class _BrewLogoState extends State<BrewLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size * 1.25,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) =>
            CustomPaint(painter: _BrewLogoPainter(_controller.value)),
      ),
    );
  }
}

class _BrewLogoPainter extends CustomPainter {
  _BrewLogoPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cupTop = h * 0.42;
    final cupBottom = h * 0.92;
    final cupLeft = w * 0.16;
    final cupRight = w * 0.78;

    // Cup body — a rounded trapezoid filled with the sunrise gradient.
    final cup = Path()
      ..moveTo(cupLeft, cupTop)
      ..lineTo(cupRight, cupTop)
      ..lineTo(cupRight - w * 0.07, cupBottom)
      ..quadraticBezierTo(
        (cupLeft + cupRight) / 2,
        cupBottom + h * 0.045,
        cupLeft + w * 0.07,
        cupBottom,
      )
      ..close();

    final cupPaint = Paint()
      ..shader = BrewColors.sunrise.createShader(
        Rect.fromLTRB(cupLeft, cupTop, cupRight, cupBottom),
      );
    canvas.drawShadow(cup, BrewColors.amber, 10, false);
    canvas.drawPath(cup, cupPaint);

    // Handle.
    final handlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round
      ..shader = BrewColors.sunrise.createShader(
        Rect.fromLTRB(cupRight, cupTop, w, cupBottom),
      );
    canvas.drawArc(
      Rect.fromLTRB(cupRight - w * 0.04, cupTop + h * 0.06, w * 0.98,
          cupTop + h * 0.30),
      -math.pi / 2,
      math.pi,
      false,
      handlePaint,
    );

    // Steam: three wisps rising and fading on a loop.
    for (var i = 0; i < 3; i++) {
      final phase = (t + i * 0.33) % 1.0;
      final x = cupLeft + w * (0.16 + i * 0.16);
      final rise = phase * h * 0.30;
      final opacity = math.sin(phase * math.pi).clamp(0.0, 1.0);

      final steam = Path()
        ..moveTo(x, cupTop - h * 0.06 - rise)
        ..quadraticBezierTo(
          x + w * 0.05 * math.sin(phase * math.pi * 2),
          cupTop - h * 0.15 - rise,
          x,
          cupTop - h * 0.24 - rise,
        );
      canvas.drawPath(
        steam,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.045
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.55 * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_BrewLogoPainter oldDelegate) => oldDelegate.t != t;
}
