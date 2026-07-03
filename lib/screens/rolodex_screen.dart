import 'package:flutter/material.dart';

import '../models/contact.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/status_chip.dart';
import '../widgets/tilt_card.dart';
import 'add_contact_sheet.dart';
import 'contact_detail_sheet.dart';

/// Rolodex tab: every contact, filterable by pipeline stage.
class RolodexScreen extends StatefulWidget {
  const RolodexScreen({super.key});

  @override
  State<RolodexScreen> createState() => _RolodexScreenState();
}

class _RolodexScreenState extends State<RolodexScreen> {
  ContactStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final contacts = _filter == null
        ? state.contacts
        : state.contacts.where((c) => c.status == _filter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 52, 20, 0),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Rolodex',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),
              ),
              if (!state.isPro)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Text(
                    '${state.contacts.length}/${AppState.freeContactLimit} free',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BrewColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              _FilterPill(
                label: 'All',
                selected: _filter == null,
                color: BrewColors.amber,
                onTap: () => setState(() => _filter = null),
              ),
              ...ContactStatus.values.map(
                (s) => _FilterPill(
                  label: s.label,
                  selected: _filter == s,
                  color: s.color,
                  onTap: () => setState(() => _filter = s),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: contacts.isEmpty
              ? _EmptyRolodex(filtered: _filter != null)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                  itemCount: contacts.length + 1,
                  itemBuilder: (context, i) {
                    if (i == contacts.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: GradientButton(
                          label: 'Add contact',
                          icon: Icons.person_add_alt_1_rounded,
                          onPressed: () => showAddContactSheet(context),
                        ),
                      );
                    }
                    final c = contacts[i];
                    return Entrance(
                      key: ValueKey(c.id),
                      delay: Duration(milliseconds: 60 * (i < 8 ? i : 8)),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ContactCard(contact: c),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: BrewMotion.fast,
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? color : BrewColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (contact.role.isNotEmpty) contact.role,
      if (contact.company.isNotEmpty) contact.company,
    ].join(' · ');

    return TiltCard(
      maxTilt: 0.06,
      onTap: () => showContactDetail(context, contact),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: BrewColors.nebula,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: BrewColors.violet.withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                contact.initials,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: BrewColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  StatusChip(status: contact.status, compact: true),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: BrewColors.textFaint),
          ],
        ),
      ),
    );
  }
}

class _EmptyRolodex extends StatelessWidget {
  const _EmptyRolodex({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Entrance(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: BrewColors.amber.withValues(alpha: 0.08),
                  border: Border.all(
                    color: BrewColors.amber.withValues(alpha: 0.3),
                  ),
                ),
                child: const Icon(
                  Icons.people_alt_rounded,
                  size: 40,
                  color: BrewColors.amber,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Entrance(
              delay: const Duration(milliseconds: 120),
              child: Text(
                filtered ? 'No contacts in this stage' : 'Your Rolodex is empty',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Entrance(
              delay: const Duration(milliseconds: 220),
              child: Text(
                filtered
                    ? 'Move a contact into this stage and it will appear here.'
                    : 'Add the analysts and associates you\'re reaching out '
                        'to, and Brew will keep the follow-ups on track.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: BrewColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
            if (!filtered) ...[
              const SizedBox(height: 24),
              Entrance(
                delay: const Duration(milliseconds: 320),
                child: GradientButton(
                  label: 'Add your first contact',
                  icon: Icons.person_add_alt_1_rounded,
                  expanded: false,
                  onPressed: () => showAddContactSheet(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
