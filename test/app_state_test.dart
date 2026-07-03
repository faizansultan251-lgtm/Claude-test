import 'package:coffee_chat_crm/models/contact.dart';
import 'package:coffee_chat_crm/services/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

Contact _contact(String id, {ContactStatus status = ContactStatus.toContact}) {
  return Contact(
    id: id,
    name: 'Contact $id',
    company: 'Alētheia Capital',
    role: 'Analyst',
    status: status,
  );
}

void main() {
  group('free tier limit (the paywall trigger)', () {
    test('allows exactly 5 contacts, rejects the 6th', () {
      final state = AppState();
      for (var i = 0; i < 5; i++) {
        expect(state.addContact(_contact('$i')), isTrue);
      }
      expect(state.canAddContact, isFalse);
      expect(state.addContact(_contact('6th')), isFalse);
      expect(state.contacts.length, 5);
    });

    test('pro removes the limit', () {
      final state = AppState()..upgradeToPro();
      for (var i = 0; i < 12; i++) {
        expect(state.addContact(_contact('$i')), isTrue);
      }
      expect(state.contacts.length, 12);
    });
  });

  group('funnel stats', () {
    test('outreach and response rate', () {
      final state = AppState();
      state.addContact(_contact('a', status: ContactStatus.coldMessageSent));
      state.addContact(_contact('b', status: ContactStatus.chatCompleted));
      state.addContact(_contact('c')); // still "to contact" — not outreach
      state.addContact(_contact('d', status: ContactStatus.followedUp));

      expect(state.totalOutreach, 3);
      expect(state.totalResponses, 2);
      expect(state.responseRate, closeTo(2 / 3, 0.0001));
    });

    test('response rate is null with no outreach', () {
      final state = AppState();
      state.addContact(_contact('a'));
      expect(state.responseRate, isNull);
    });
  });

  group('smart alerts (the retention hook)', () {
    test('rule 1: cold message + 5 days of silence → follow-up alert', () {
      var now = DateTime(2026, 7, 1, 9);
      final state = AppState(clock: () => now);
      final c = _contact('a');
      state.addContact(c);
      state.setStatus(c, ContactStatus.coldMessageSent);

      now = DateTime(2026, 7, 5, 9); // 4 days: too early
      expect(state.smartAlerts, isEmpty);

      now = DateTime(2026, 7, 6, 9, 1); // just past 5 days
      expect(state.smartAlerts.length, 1);
      expect(state.smartAlerts.single.kind, SmartAlertKind.followUp);
    });

    test('rule 2: chat completed + 24h → thank-you alert', () {
      var now = DateTime(2026, 7, 1, 9);
      final state = AppState(clock: () => now);
      final c = _contact('a');
      state.addContact(c);
      state.setStatus(c, ContactStatus.chatCompleted);

      now = DateTime(2026, 7, 1, 20); // 11h: too early
      expect(state.smartAlerts, isEmpty);

      now = DateTime(2026, 7, 2, 9, 1); // past 24h
      expect(state.smartAlerts.length, 1);
      expect(state.smartAlerts.single.kind, SmartAlertKind.thankYou);
    });

    test('advancing the status clears the pending alert', () {
      var now = DateTime(2026, 7, 1, 9);
      final state = AppState(clock: () => now);
      final c = _contact('a');
      state.addContact(c);
      state.setStatus(c, ContactStatus.coldMessageSent);

      now = DateTime(2026, 7, 10, 9);
      expect(state.smartAlerts, isNotEmpty);

      state.setStatus(c, ContactStatus.chatScheduled,
          chatAt: DateTime(2026, 7, 12, 15));
      expect(state.smartAlerts, isEmpty);
    });

    test('dismissed alerts stay dismissed for that status change', () {
      var now = DateTime(2026, 7, 1, 9);
      final state = AppState(clock: () => now);
      final c = _contact('a');
      state.addContact(c);
      state.setStatus(c, ContactStatus.coldMessageSent);

      now = DateTime(2026, 7, 10, 9);
      state.dismissAlert(state.smartAlerts.single);
      expect(state.smartAlerts, isEmpty);
    });
  });

  group('upcoming chats', () {
    test('only future scheduled chats, soonest first', () {
      final now = DateTime(2026, 7, 3, 12);
      final state = AppState(clock: () => now);

      final past = _contact('past');
      final soon = _contact('soon');
      final later = _contact('later');
      state.addContact(past);
      state.addContact(later);
      state.addContact(soon);
      state.setStatus(past, ContactStatus.chatScheduled,
          chatAt: DateTime(2026, 7, 1, 10));
      state.setStatus(later, ContactStatus.chatScheduled,
          chatAt: DateTime(2026, 7, 9, 10));
      state.setStatus(soon, ContactStatus.chatScheduled,
          chatAt: DateTime(2026, 7, 4, 10));

      final upcoming = state.upcomingChats;
      expect(upcoming.map((c) => c.id).toList(), ['soon', 'later']);
    });
  });

  group('contact model', () {
    test('serializes round-trip', () {
      final c = Contact(
        id: '42',
        name: 'Jordan Lee',
        company: 'Alētheia Capital',
        role: 'Analyst',
        linkedInUrl: 'https://linkedin.com/in/jordanlee',
        status: ContactStatus.chatScheduled,
        chatAt: DateTime(2026, 7, 10, 15, 30),
        notes: 'Met at info session',
      );
      final restored = Contact.fromJson(c.toJson());
      expect(restored.id, c.id);
      expect(restored.name, c.name);
      expect(restored.company, c.company);
      expect(restored.role, c.role);
      expect(restored.linkedInUrl, c.linkedInUrl);
      expect(restored.status, c.status);
      expect(restored.chatAt, c.chatAt);
      expect(restored.notes, c.notes);
    });

    test('initials handle full, single and empty names', () {
      expect(_contact('a').initials, isNotEmpty);
      expect(
        Contact(id: 'x', name: 'Jordan Lee', company: '', role: '').initials,
        'JL',
      );
      expect(
        Contact(id: 'y', name: 'Cher', company: '', role: '').initials,
        'C',
      );
      expect(
        Contact(id: 'z', name: '  ', company: '', role: '').initials,
        '?',
      );
    });
  });
}
