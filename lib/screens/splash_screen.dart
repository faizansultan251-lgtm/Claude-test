import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/brew_logo.dart';
import '../widgets/entrance.dart';

/// First frame of the app: logo pours in, wordmark shimmers, then hands off.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2100)).then((_) {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuroraBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: BrewMotion.spring,
                builder: (context, t, child) => Transform.scale(
                  scale: 0.4 + 0.6 * t,
                  child: Opacity(opacity: t.clamp(0, 1), child: child),
                ),
                child: const BrewLogo(size: 110),
              ),
              const SizedBox(height: 20),
              Entrance(
                delay: const Duration(milliseconds: 450),
                child: ShaderMask(
                  shaderCallback: (bounds) =>
                      BrewColors.sunrise.createShader(bounds),
                  child: const Text(
                    'Brew',
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Entrance(
                delay: Duration(milliseconds: 700),
                child: Text(
                  'Your coffee chat CRM',
                  style: TextStyle(
                    color: BrewColors.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
