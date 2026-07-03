import 'package:flutter/material.dart';

import '../models/script_template.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/tilt_card.dart';

/// Alerts tab: the retention hook. Surfaces exactly who needs a follow-up
/// (5 days of silence) or a thank-you (24h after a chat), with the script
/// one tap away.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final alerts = state.smartAlerts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 52, 20, 4),
          child: Text(
            'Alerts',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Brew watches the clock so you don\'t have to.',
            style: TextStyle(color: BrewColors.textSecondary, fontSize: 14),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: alerts.isEmpty
              ? const _AllCaughtUp()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                  itemCount: alerts.length,
                  itemBuilder: (context, i) {
                    final alert = alerts[i];
                    return Entrance(
                      key: ValueKey(
                        '${alert.contact.id}-${alert.kind.name}',
                      ),
                      delay: Duration(milliseconds: 80 * (i < 6 ? i : 6)),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _AlertCard(alert: alert),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final SmartAlert alert;

  bool get _isFollowUp => alert.kind == SmartAlertKind.followUp;

  String _script(AppState state) {
    final wanted =
        _isFollowUp ? VaultCategory.followUp : VaultCategory.thankYou;
    final template = kScriptVault.firstWhere(
      (s) => s.category == wanted && !s.isPro,
      orElse: () => kScriptVault.first,
    );
    final c = alert.contact;
    return template.personalize(
      name: c.name.split(RegExp(r'\s+')).first,
      company: c.company.isEmpty ? '[Company]' : c.company,
      role: c.role.isEmpty ? '[Role]' : c.role,
      you: state.userName.isEmpty ? '[Your name]' : state.userName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final color = _isFollowUp ? BrewColors.amber : BrewColors.rose;
    final c = alert.contact;

    return TiltCard(
      maxTilt: 0.05,
      child: GlassCard(
        glow: color,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _isFollowUp
                        ? Icons.replay_rounded
                        : Icons.favorite_rounded,
                    color: color,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _isFollowUp
                        ? 'Time to circle back!'
                        : 'Send a thank-you to stand out',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: color,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => state.dismissAlert(alert),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: BrewColors.textFaint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _isFollowUp
                  ? '${c.name} hasn\'t replied since your cold message '
                      '${timeAgo(c.statusUpdatedAt)}. A friendly nudge works '
                      'wonders.'
                  : 'You chatted with ${c.name} ${timeAgo(c.statusUpdatedAt)}. '
                      'A thank-you within a day is what they remember.',
              style: const TextStyle(
                color: BrewColors.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => copyToClipboard(context, _script(state)),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: color.withValues(alpha: 0.45)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.copy_rounded, size: 16, color: color),
                    const SizedBox(width: 8),
                    Text(
                      _isFollowUp
                          ? 'Tap to copy your follow-up script'
                          : 'Tap to copy your thank-you template',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllCaughtUp extends StatelessWidget {
  const _AllCaughtUp();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 44),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Entrance(
              child: Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: BrewColors.mint.withValues(alpha: 0.08),
                  border: Border.all(
                    color: BrewColors.mint.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 44,
                  color: BrewColors.mint,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Entrance(
              delay: Duration(milliseconds: 120),
              child: Text(
                'All caught up',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 8),
            const Entrance(
              delay: Duration(milliseconds: 220),
              child: Text(
                'When a contact goes quiet for 5 days, or a chat wraps up '
                'and it\'s thank-you time, you\'ll see it here first.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: BrewColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
