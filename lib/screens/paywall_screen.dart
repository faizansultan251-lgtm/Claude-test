import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';

/// Opens the Pro upgrade screen as a full-screen dialog.
Future<void> showPaywall(BuildContext context) {
  final state = AppScope.of(context);
  return Navigator.of(context).push(
    PageRouteBuilder(
      fullscreenDialog: true,
      transitionDuration: BrewMotion.medium,
      reverseTransitionDuration: BrewMotion.fast,
      pageBuilder: (_, __, ___) =>
          AppScope(state: state, child: const PaywallScreen()),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: BrewMotion.glide,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen>
    with SingleTickerProviderStateMixin {
  bool _yearly = true;
  bool _celebrating = false;

  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _upgrade() async {
    // In production this is where RevenueCat's purchase flow runs; the MVP
    // unlocks Pro locally so the full experience is testable end-to-end.
    AppScope.of(context).upgradeToPro();
    setState(() => _celebrating = true);
    await _confetti.forward();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuroraBackground(
        child: Stack(
          children: [
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: BrewColors.textSecondary,
                      ),
                    ),
                  ),
                  Entrance(
                    child: Container(
                      width: 74,
                      height: 74,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: BrewColors.sunrise,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: BrewColors.amber.withValues(alpha: 0.55),
                            blurRadius: 34,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        size: 38,
                        color: Color(0xFF241505),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Entrance(
                    delay: Duration(milliseconds: 100),
                    child: Text(
                      'Go Pro.\nLand the offer.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Entrance(
                    delay: Duration(milliseconds: 180),
                    child: Text(
                      'You\'ve hit the 5-contact free limit. Serious '
                      'recruiting seasons need more runway.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: BrewColors.textSecondary,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Entrance(
                    delay: const Duration(milliseconds: 260),
                    child: GlassCard(
                      child: Column(
                        children: const [
                          _Perk(
                            icon: Icons.all_inclusive_rounded,
                            color: BrewColors.amber,
                            title: 'Unlimited contacts',
                            subtitle: 'Track every analyst, associate and MD.',
                          ),
                          _Perk(
                            icon: Icons.menu_book_rounded,
                            color: BrewColors.violet,
                            title: 'Full Script Vault',
                            subtitle:
                                'Advanced outreach, interview prep and AI '
                                'prompts.',
                          ),
                          _Perk(
                            icon: Icons.notifications_active_rounded,
                            color: BrewColors.rose,
                            title: 'Smart alerts on everything',
                            subtitle:
                                'Follow-up and thank-you nudges across your '
                                'whole pipeline.',
                          ),
                          _Perk(
                            icon: Icons.event_available_rounded,
                            color: BrewColors.mint,
                            title: 'Priority calendar syncing',
                            subtitle: 'Coffee chats, straight to your phone.',
                            last: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Entrance(
                    delay: const Duration(milliseconds: 340),
                    child: Row(
                      children: [
                        Expanded(
                          child: _PlanCard(
                            title: 'Yearly',
                            price: '\$39.99',
                            per: '/year',
                            badge: 'SAVE 33%',
                            selected: _yearly,
                            onTap: () => setState(() => _yearly = true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PlanCard(
                            title: 'Monthly',
                            price: '\$4.99',
                            per: '/month',
                            selected: !_yearly,
                            onTap: () => setState(() => _yearly = false),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Entrance(
                    delay: const Duration(milliseconds: 420),
                    child: GradientButton(
                      label: _yearly
                          ? 'Unlock Pro — \$39.99/yr'
                          : 'Unlock Pro — \$4.99/mo',
                      icon: Icons.workspace_premium_rounded,
                      onPressed: _celebrating ? null : _upgrade,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Cancel anytime. Your contacts stay yours, forever.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: BrewColors.textFaint, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (_celebrating)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _confetti,
                    builder: (context, _) => CustomPaint(
                      painter: _ConfettiPainter(_confetti.value),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.last = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: BrewColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.per,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String price;
  final String per;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: BrewMotion.fast,
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? BrewColors.amber.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? BrewColors.amber
                : Colors.white.withValues(alpha: 0.1),
            width: selected ? 1.8 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: BrewColors.amber.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: selected
                          ? BrewColors.amber
                          : BrewColors.textSecondary,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      gradient: BrewColors.sunrise,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                        color: Color(0xFF241505),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              price,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              per,
              style: const TextStyle(
                color: BrewColors.textFaint,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);

  final double t;

  static final _random = math.Random(7);
  static final List<_Particle> _particles = List.generate(90, (_) {
    return _Particle(
      x: _random.nextDouble(),
      drift: (_random.nextDouble() - 0.5) * 0.4,
      speed: 0.6 + _random.nextDouble() * 0.8,
      size: 5 + _random.nextDouble() * 6,
      color: [
        BrewColors.amber,
        BrewColors.gold,
        BrewColors.ember,
        BrewColors.violet,
        BrewColors.mint,
        BrewColors.rose,
      ][_random.nextInt(6)],
      spin: _random.nextDouble() * math.pi * 2,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final progress = (t * p.speed) % 1.0;
      final x = (p.x + p.drift * progress) * size.width;
      final y = progress * (size.height + 40) - 20;
      final opacity = (1 - t).clamp(0.0, 1.0);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin + progress * math.pi * 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = p.color.withValues(alpha: opacity),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.t != t;
}

class _Particle {
  const _Particle({
    required this.x,
    required this.drift,
    required this.speed,
    required this.size,
    required this.color,
    required this.spin,
  });

  final double x;
  final double drift;
  final double speed;
  final double size;
  final Color color;
  final double spin;
}
