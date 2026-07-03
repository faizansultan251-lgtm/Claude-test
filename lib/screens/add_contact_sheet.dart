import 'package:flutter/material.dart';

import '../models/contact.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/gradient_button.dart';
import '../widgets/status_chip.dart';
import 'paywall_screen.dart';

/// Opens the add/edit contact sheet. Adding past the free limit routes to
/// the paywall instead — the monetization moment.
Future<void> showAddContactSheet(BuildContext context, {Contact? existing}) {
  final state = AppScope.of(context);
  if (existing == null && !state.canAddContact) {
    return showPaywall(context);
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => AppScope(
      state: state,
      child: _ContactSheet(existing: existing),
    ),
  );
}

class _ContactSheet extends StatefulWidget {
  const _ContactSheet({this.existing});

  final Contact? existing;

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _company = TextEditingController(text: widget.existing?.company);
  late final _role = TextEditingController(text: widget.existing?.role);
  late final _linkedIn =
      TextEditingController(text: widget.existing?.linkedInUrl);
  late ContactStatus _status =
      widget.existing?.status ?? ContactStatus.toContact;

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _role.dispose();
    _linkedIn.dispose();
    super.dispose();
  }

  void _save() {
    final state = AppScope.of(context);
    final existing = widget.existing;
    if (existing != null) {
      existing
        ..name = _name.text.trim()
        ..company = _company.text.trim()
        ..role = _role.text.trim()
        ..linkedInUrl = _linkedIn.text.trim();
      if (existing.status != _status) {
        state.setStatus(existing, _status);
      } else {
        state.updateContact(existing);
      }
    } else {
      state.addContact(
        Contact(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: _name.text.trim(),
          company: _company.text.trim(),
          role: _role.text.trim(),
          linkedInUrl: _linkedIn.text.trim(),
          status: _status,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    final canSave = _name.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: BrewColors.inkRaised,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 20),
              Text(
                editing ? 'Edit contact' : 'New contact',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _company,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Company'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _role,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Role'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _linkedIn,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'LinkedIn URL',
                  hintText: 'linkedin.com/in/…',
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'STATUS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: BrewColors.textFaint,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ContactStatus.values.map((s) {
                  final selected = s == _status;
                  return GestureDetector(
                    onTap: () => setState(() => _status = s),
                    child: AnimatedScale(
                      duration: BrewMotion.fast,
                      scale: selected ? 1.06 : 1,
                      child: Opacity(
                        opacity: selected ? 1 : 0.45,
                        child: StatusChip(status: s),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 26),
              GradientButton(
                label: editing ? 'Save changes' : 'Add to Rolodex',
                icon: editing ? Icons.check_rounded : Icons.person_add_alt_1_rounded,
                onPressed: canSave ? _save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
