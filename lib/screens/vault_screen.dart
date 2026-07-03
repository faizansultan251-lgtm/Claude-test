import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/script_template.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/tilt_card.dart';
import 'paywall_screen.dart';

/// Vault tab: the proprietary script library. Free tier sees three scripts;
/// the rest shimmer behind the Pro lock.
class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  VaultCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scripts = _filter == null
        ? kScriptVault
        : kScriptVault.where((s) => s.category == _filter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 52, 20, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Script Vault',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),
              ),
              if (state.isPro)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: BrewColors.sunrise,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'PRO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: Color(0xFF241505),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Battle-tested messages. Tap any card to copy.',
            style: TextStyle(color: BrewColors.textSecondary, fontSize: 14),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              _CategoryPill(
                label: 'All',
                icon: Icons.apps_rounded,
                color: BrewColors.amber,
                selected: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              ...VaultCategory.values.map(
                (cat) => _CategoryPill(
                  label: cat.label,
                  icon: cat.icon,
                  color: cat.color,
                  selected: _filter == cat,
                  onTap: () => setState(() => _filter = cat),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            itemCount: scripts.length,
            itemBuilder: (context, i) {
              final script = scripts[i];
              final locked = script.isPro && !state.isPro;
              return Entrance(
                key: ValueKey(script.id),
                delay: Duration(milliseconds: 70 * (i < 7 ? i : 7)),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ScriptCard(script: script, locked: locked),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: BrewMotion.fast,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? color.withValues(alpha: 0.7)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 14, color: selected ? color : BrewColors.textFaint),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? color : BrewColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScriptCard extends StatelessWidget {
  const _ScriptCard({required this.script, required this.locked});

  final ScriptTemplate script;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final cat = script.category;

    final card = GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(cat.icon, size: 16, color: cat.color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  script.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                  ),
                ),
              ),
              if (script.isPro)
                ShaderMask(
                  shaderCallback: (b) => BrewColors.sunrise.createShader(b),
                  child: const Text(
                    'PRO',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            script.body,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: BrewColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.copy_rounded, size: 14, color: cat.color),
                const SizedBox(width: 6),
                Text(
                  'Tap to copy',
                  style: TextStyle(
                    color: cat.color,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (!locked) {
      return TiltCard(
        maxTilt: 0.05,
        onTap: () => copyToClipboard(context, script.body),
        child: card,
      );
    }

    // Locked: content is blurred behind a lock overlay; tap opens paywall.
    return TiltCard(
      maxTilt: 0.05,
      onTap: () => showPaywall(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            card,
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  alignment: Alignment.center,
                  color: BrewColors.ink.withValues(alpha: 0.35),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: BrewColors.sunrise,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: BrewColors.amber.withValues(alpha: 0.5),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          color: Color(0xFF241505),
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Unlock with Pro',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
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
