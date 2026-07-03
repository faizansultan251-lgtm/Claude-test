import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/aurora_background.dart';
import 'alerts_screen.dart';
import 'dashboard_screen.dart';
import 'rolodex_screen.dart';
import 'vault_screen.dart';

/// The main app frame: four tabs behind a floating glass nav bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _tabs = [
    (icon: Icons.dashboard_rounded, label: 'Home'),
    (icon: Icons.people_alt_rounded, label: 'Rolodex'),
    (icon: Icons.notifications_active_rounded, label: 'Alerts'),
    (icon: Icons.menu_book_rounded, label: 'Vault'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final alertCount = state.smartAlerts.length;

    return Scaffold(
      extendBody: true,
      body: AuroraBackground(
        child: AnimatedSwitcher(
          duration: BrewMotion.medium,
          switchInCurve: BrewMotion.glide,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.015),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_tab),
            child: switch (_tab) {
              0 => const DashboardScreen(),
              1 => const RolodexScreen(),
              2 => const AlertsScreen(),
              _ => const VaultScreen(),
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: BrewColors.inkFloating.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final selected = _tab == i;
              final showBadge = i == 2 && alertCount > 0;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _tab = i);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: BrewMotion.medium,
                            curve: BrewMotion.spring,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              gradient: selected ? BrewColors.sunrise : null,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              _tabs[i].icon,
                              size: 23,
                              color: selected
                                  ? const Color(0xFF241505)
                                  : BrewColors.textFaint,
                            ),
                          ),
                          if (showBadge)
                            Positioned(
                              top: -3,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4.5),
                                decoration: const BoxDecoration(
                                  color: BrewColors.rose,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$alertCount',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: BrewMotion.fast,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          color: selected
                              ? BrewColors.amber
                              : BrewColors.textFaint,
                          letterSpacing: 0.3,
                        ),
                        child: Text(_tabs[i].label),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
