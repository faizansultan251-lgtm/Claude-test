import 'package:flutter/material.dart';

import '../models/contact.dart';
import '../models/script_template.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/status_chip.dart';
import 'add_contact_sheet.dart';

/// Full contact view: advance the pipeline stage, schedule the chat,
/// grab the right script for the moment, edit or delete.
Future<void> showContactDetail(BuildContext context, Contact contact) {
  final state = AppScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => AppScope(
      state: state,
      child: _ContactDetail(contactId: contact.id),
    ),
  );
}

class _ContactDetail extends StatelessWidget {
  const _ContactDetail({required this.contactId});

  final String contactId;

  ScriptTemplate? _suggestedScript(Contact c, AppState state) {
    final wanted = switch (c.status) {
      ContactStatus.toContact => VaultCategory.outreach,
      ContactStatus.coldMessageSent => VaultCategory.followUp,
      ContactStatus.chatScheduled => VaultCategory.interviewPrep,
      ContactStatus.chatCompleted => VaultCategory.thankYou,
      ContactStatus.followedUp => null,
    };
    if (wanted == null) return null;
    for (final s in state.unlockedScripts) {
      if (s.category == wanted) return s;
    }
    return null;
  }

  Future<void> _pickChatTime(BuildContext context, AppState state,
      Contact contact) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDate: contact.chatAt ?? now,
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        contact.chatAt ?? now.add(const Duration(hours: 1)),
      ),
    );
    if (time == null) return;
    state.setStatus(
      contact,
      ContactStatus.chatScheduled,
      chatAt: DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final matches = state.contacts.where((c) => c.id == contactId);
    if (matches.isEmpty) {
      // Contact was deleted while the sheet was open.
      return const SizedBox.shrink();
    }
    final contact = matches.first;
    final script = _suggestedScript(contact, state);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.94,
      minChildSize: 0.5,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: BrewColors.inkRaised,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Hero(
                  tag: 'avatar-${contact.id}',
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: BrewColors.nebula,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: BrewColors.violet.withValues(alpha: 0.45),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Text(
                      contact.initials,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [
                          if (contact.role.isNotEmpty) contact.role,
                          if (contact.company.isNotEmpty) contact.company,
                        ].join(' at '),
                        style: const TextStyle(
                          color: BrewColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    showAddContactSheet(context, existing: contact);
                  },
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: BrewColors.textSecondary,
                  ),
                ),
              ],
            ),
            if (contact.linkedInUrl.isNotEmpty) ...[
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => copyToClipboard(context, contact.linkedInUrl),
                child: Row(
                  children: [
                    const Icon(Icons.link_rounded,
                        size: 16, color: BrewColors.blue),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        contact.linkedInUrl,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: BrewColors.blue,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(Icons.copy_rounded,
                        size: 14, color: BrewColors.textFaint),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 26),
            const Text(
              'PIPELINE STAGE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: BrewColors.textFaint,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ContactStatus.values.map((s) {
                final selected = s == contact.status;
                return GestureDetector(
                  onTap: () {
                    if (s == ContactStatus.chatScheduled) {
                      _pickChatTime(context, state, contact);
                    } else {
                      state.setStatus(contact, s);
                    }
                  },
                  child: AnimatedScale(
                    duration: BrewMotion.fast,
                    scale: selected ? 1.06 : 1,
                    child: Opacity(
                      opacity: selected ? 1 : 0.4,
                      child: StatusChip(status: s),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (contact.status == ContactStatus.chatScheduled) ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _pickChatTime(context, state, contact),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: BrewColors.violet.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: BrewColors.violet.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded,
                          color: BrewColors.violet, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          contact.chatAt == null
                              ? 'Tap to schedule the coffee chat'
                              : formatDateTime(contact.chatAt!),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: BrewColors.violet,
                          ),
                        ),
                      ),
                      const Icon(Icons.edit_calendar_rounded,
                          color: BrewColors.violet, size: 18),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Last updated ${timeAgo(contact.statusUpdatedAt)}',
                style: const TextStyle(
                  color: BrewColors.textFaint,
                  fontSize: 12,
                ),
              ),
            ),
            if (script != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      BrewColors.amber.withValues(alpha: 0.12),
                      BrewColors.ember.withValues(alpha: 0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: BrewColors.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            size: 16, color: BrewColors.gold),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'SUGGESTED: ${script.title.toUpperCase()}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                              color: BrewColors.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      script.personalize(
                        name: contact.name.split(RegExp(r'\s+')).first,
                        company: contact.company.isEmpty
                            ? '[Company]'
                            : contact.company,
                        role: contact.role.isEmpty ? '[Role]' : contact.role,
                        you: state.userName.isEmpty
                            ? '[Your name]'
                            : state.userName,
                      ),
                      style: const TextStyle(fontSize: 14, height: 1.55),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => copyToClipboard(
                          context,
                          script.personalize(
                            name: contact.name.split(RegExp(r'\s+')).first,
                            company: contact.company.isEmpty
                                ? '[Company]'
                                : contact.company,
                            role:
                                contact.role.isEmpty ? '[Role]' : contact.role,
                            you: state.userName.isEmpty
                                ? '[Your name]'
                                : state.userName,
                          ),
                        ),
                        icon: const Icon(Icons.copy_rounded,
                            size: 16, color: BrewColors.amber),
                        label: const Text(
                          'Copy',
                          style: TextStyle(
                            color: BrewColors.amber,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            TextButton.icon(
              onPressed: () {
                state.removeContact(contact);
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.delete_outline_rounded,
                  color: BrewColors.rose, size: 20),
              label: const Text(
                'Delete contact',
                style: TextStyle(
                  color: BrewColors.rose,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
