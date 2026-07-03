import 'package:flutter/material.dart';

import '../theme.dart';

/// A number that rolls up to its value with an easing curve.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 1100),
  });

  final num value;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: BrewMotion.settle,
      builder: (context, v, _) {
        final text = value is int ? v.round().toString() : v.toStringAsFixed(0);
        return Text('$text$suffix', style: style);
      },
    );
  }
}
