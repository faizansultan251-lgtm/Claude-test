import 'package:flutter/material.dart';

import '../models/contact.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/animated_counter.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/tilt_card.dart';
import 'add_contact_sheet.dart';

/// Home tab: the funnel dashboard — pipeline stats, funnel viz and
/// upcoming coffee chats.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final rate = state.responseRate;
    final upcoming = state.upcomingChats;
    final alerts = state.smartAlerts;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        const SizedBox(height: 36),
        Entrance(child: _Greeting(name: state.userName)),
        const SizedBox(height: 22),
        Entrance(
          delay: const Duration(milliseconds: 100),
          child: Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Outreach sent',
                  icon: Icons.send_rounded,
                  color: BrewColors.blue,
                  value: AnimatedCounter(
                    value: state.totalOutreach,
                    style: _StatTile.numberStyle,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _StatTile(
                  label: 'Response rate',
                  icon: Icons.bolt_rounded,
                  color: BrewColors.mint,
                  value: rate == null
                      ? Text('—', style: _StatTile.numberStyle)
                      : AnimatedCounter(
                          value: (rate * 100).round(),
                          suffix: '%',
                          style: _StatTile.numberStyle,
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Entrance(
          delay: const Duration(milliseconds: 200),
          child: _FunnelCard(state: state),
        ),
        if (alerts.isNotEmpty) ...[
          const SizedBox(height: 14),
          Entrance(
            delay: const Duration(milliseconds: 280),
            child: _AlertsTeaser(count: alerts.length),
          ),
        ],
        const SizedBox(height: 14),
        Entrance(
          delay: const Duration(milliseconds: 320),
          child: _UpcomingChats(upcoming: upcoming),
        ),
        const SizedBox(height: 22),
        Entrance(
          delay: const Duration(milliseconds: 400),
          child: _QuickAdd(onTap: () => showAddContactSheet(context)),
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final salutation = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final first = name.isEmpty ? '' : ', ${name.split(RegExp(r'\s+')).first}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$salutation$first',
              style: const TextStyle(
                color: BrewColors.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.local_cafe_rounded,
              size: 16,
              color: BrewColors.amber,
            ),
          ],
        ),
        const SizedBox(height: 4),
        ShaderMask(
          shaderCallback: (b) => BrewColors.sunrise.createShader(b),
          child: const Text(
            'Your pipeline',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
  });

  static const numberStyle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w900,
    letterSpacing: -1,
    height: 1.1,
  );

  final String label;
  final IconData icon;
  final Color color;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return TiltCard(
      child: GlassCard(
        glow: color,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 12),
            value,
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: BrewColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FunnelCard extends StatelessWidget {
  const _FunnelCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final counts = {
      for (final s in ContactStatus.values) s: state.countFor(s),
    };
    final max = counts.values.fold<int>(0, (a, b) => a > b ? a : b);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'The funnel',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          if (state.contacts.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Text(
                'Add your first contact and watch the funnel fill up.',
                style: TextStyle(color: BrewColors.textFaint, fontSize: 13.5),
              ),
            )
          else
            ...ContactStatus.values.map(
              (s) => _FunnelRow(
                status: s,
                count: counts[s]!,
                fraction: max == 0 ? 0 : counts[s]! / max,
              ),
            ),
        ],
      ),
    );
  }
}

class _FunnelRow extends StatelessWidget {
  const _FunnelRow({
    required this.status,
    required this.count,
    required this.fraction,
  });

  final ContactStatus status;
  final int count;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 128,
            child: Row(
              children: [
                Icon(status.icon, size: 14, color: status.color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    status.label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: BrewColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 10,
                child: Stack(
                  children: [
                    Container(color: Colors.white.withValues(alpha: 0.06)),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: fraction),
                      duration: const Duration(milliseconds: 1200),
                      curve: BrewMotion.settle,
                      builder: (context, f, _) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: f.clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                status.color.withValues(alpha: 0.65),
                                status.color,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: status.color.withValues(alpha: 0.5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 22,
            child: Text(
              '$count',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: count > 0 ? status.color : BrewColors.textFaint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertsTeaser extends StatelessWidget {
  const _AlertsTeaser({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      glow: BrewColors.rose,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: BrewColors.rose.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: BrewColors.rose,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              count == 1
                  ? '1 contact needs a nudge — check Alerts'
                  : '$count contacts need a nudge — check Alerts',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: BrewColors.textFaint,
          ),
        ],
      ),
    );
  }
}

class _UpcomingChats extends StatelessWidget {
  const _UpcomingChats({required this.upcoming});

  final List<Contact> upcoming;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.event_rounded, size: 18, color: BrewColors.violet),
              SizedBox(width: 8),
              Text(
                'Upcoming coffee chats',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (upcoming.isEmpty)
            const Text(
              'Nothing on the calendar yet. Schedule a chat from a '
              'contact\'s card and it shows up here.',
              style: TextStyle(color: BrewColors.textFaint, fontSize: 13.5),
            )
          else
            ...upcoming.take(3).map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: BrewColors.nebula,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Text(
                            c.initials,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              Text(
                                formatDateTime(c.chatAt!),
                                style: const TextStyle(
                                  color: BrewColors.violet,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _QuickAdd extends StatelessWidget {
  const _QuickAdd({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TiltCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: BrewColors.amber.withValues(alpha: 0.45),
            width: 1.4,
          ),
          color: BrewColors.amber.withValues(alpha: 0.06),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add_alt_1_rounded, color: BrewColors.amber),
            SizedBox(width: 10),
            Text(
              'Add a new contact',
              style: TextStyle(
                color: BrewColors.amber,
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
