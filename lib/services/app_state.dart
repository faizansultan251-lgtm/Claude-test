import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact.dart';
import '../models/script_template.dart';

/// A smart alert produced by the retention-hook rules.
class SmartAlert {
  const SmartAlert({
    required this.contact,
    required this.kind,
    required this.dueSince,
  });

  final Contact contact;
  final SmartAlertKind kind;
  final DateTime dueSince;
}

enum SmartAlertKind { followUp, thankYou }

/// Single source of truth for the app: contacts, pro status, onboarding,
/// and the smart-alert engine. Persisted locally as JSON.
class AppState extends ChangeNotifier {
  AppState({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const int freeContactLimit = 5;
  static const Duration followUpAfter = Duration(days: 5);
  static const Duration thankYouAfter = Duration(hours: 24);

  static const _storageKey = 'brew.state.v1';

  final DateTime Function() _clock;
  SharedPreferences? _prefs;

  final List<Contact> _contacts = [];
  bool _isPro = false;
  bool _onboarded = false;
  String _userName = '';
  String _dreamCompany = '';
  final Set<String> _dismissedAlerts = {};

  bool _loaded = false;

  List<Contact> get contacts => List.unmodifiable(_contacts);
  bool get isPro => _isPro;
  bool get onboarded => _onboarded;
  bool get loaded => _loaded;
  String get userName => _userName;
  String get dreamCompany => _dreamCompany;

  // ---------------------------------------------------------------- loading

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_storageKey);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _isPro = data['isPro'] as bool? ?? false;
        _onboarded = data['onboarded'] as bool? ?? false;
        _userName = data['userName'] as String? ?? '';
        _dreamCompany = data['dreamCompany'] as String? ?? '';
        _dismissedAlerts
          ..clear()
          ..addAll(
            (data['dismissedAlerts'] as List<dynamic>? ?? []).cast<String>(),
          );
        _contacts
          ..clear()
          ..addAll(
            (data['contacts'] as List<dynamic>? ?? []).map(
              (c) => Contact.fromJson(c as Map<String, dynamic>),
            ),
          );
      } catch (_) {
        // Corrupt state: start fresh rather than crash on launch.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'isPro': _isPro,
        'onboarded': _onboarded,
        'userName': _userName,
        'dreamCompany': _dreamCompany,
        'dismissedAlerts': _dismissedAlerts.toList(),
        'contacts': _contacts.map((c) => c.toJson()).toList(),
      }),
    );
  }

  // ------------------------------------------------------------- onboarding

  void completeOnboarding({required String name, required String company}) {
    _userName = name.trim();
    _dreamCompany = company.trim();
    _onboarded = true;
    notifyListeners();
    _persist();
  }

  // ---------------------------------------------------------------- rolodex

  /// Whether another contact can be added on the current tier.
  bool get canAddContact => _isPro || _contacts.length < freeContactLimit;

  int get remainingFreeSlots =>
      _isPro ? -1 : (freeContactLimit - _contacts.length).clamp(0, 5);

  /// Returns false when the free limit is hit (caller shows the paywall).
  bool addContact(Contact contact) {
    if (!canAddContact) return false;
    _contacts.insert(0, contact);
    notifyListeners();
    _persist();
    return true;
  }

  void updateContact(Contact contact) {
    final i = _contacts.indexWhere((c) => c.id == contact.id);
    if (i == -1) return;
    _contacts[i] = contact;
    notifyListeners();
    _persist();
  }

  void setStatus(Contact contact, ContactStatus status, {DateTime? chatAt}) {
    if (contact.status == status && chatAt == null) return;
    contact
      ..status = status
      ..statusUpdatedAt = _clock();
    if (chatAt != null) contact.chatAt = chatAt;
    if (status != ContactStatus.chatScheduled && chatAt == null) {
      // Keep the chat time only while it is still relevant to the stage.
      if (status == ContactStatus.toContact ||
          status == ContactStatus.coldMessageSent) {
        contact.chatAt = null;
      }
    }
    notifyListeners();
    _persist();
  }

  void removeContact(Contact contact) {
    _contacts.removeWhere((c) => c.id == contact.id);
    notifyListeners();
    _persist();
  }

  // ------------------------------------------------------------------ stats

  int get totalOutreach => _contacts.where((c) => c.outreachSent).length;

  int get totalResponses => _contacts.where((c) => c.responded).length;

  /// Response rate in [0, 1], or null when there is no outreach yet.
  double? get responseRate =>
      totalOutreach == 0 ? null : totalResponses / totalOutreach;

  int countFor(ContactStatus status) =>
      _contacts.where((c) => c.status == status).length;

  /// Chats scheduled from now onward, soonest first.
  List<Contact> get upcomingChats {
    final now = _clock();
    final list = _contacts
        .where(
          (c) =>
              c.status == ContactStatus.chatScheduled &&
              c.chatAt != null &&
              c.chatAt!.isAfter(now),
        )
        .toList()
      ..sort((a, b) => a.chatAt!.compareTo(b.chatAt!));
    return list;
  }

  // ---------------------------------------------------------- smart alerts

  /// The retention hook. Rule 1: cold message sent + 5 days of silence.
  /// Rule 2: chat completed + 24 hours → send the thank-you.
  List<SmartAlert> get smartAlerts {
    final now = _clock();
    final alerts = <SmartAlert>[];
    for (final c in _contacts) {
      if (_dismissedAlerts.contains(_alertKey(c))) continue;
      if (c.status == ContactStatus.coldMessageSent) {
        final due = c.statusUpdatedAt.add(followUpAfter);
        if (now.isAfter(due)) {
          alerts.add(
            SmartAlert(
              contact: c,
              kind: SmartAlertKind.followUp,
              dueSince: due,
            ),
          );
        }
      } else if (c.status == ContactStatus.chatCompleted) {
        final due = c.statusUpdatedAt.add(thankYouAfter);
        if (now.isAfter(due)) {
          alerts.add(
            SmartAlert(
              contact: c,
              kind: SmartAlertKind.thankYou,
              dueSince: due,
            ),
          );
        }
      }
    }
    alerts.sort((a, b) => a.dueSince.compareTo(b.dueSince));
    return alerts;
  }

  String _alertKey(Contact c) =>
      '${c.id}:${c.status.name}:${c.statusUpdatedAt.toIso8601String()}';

  void dismissAlert(SmartAlert alert) {
    _dismissedAlerts.add(_alertKey(alert.contact));
    notifyListeners();
    _persist();
  }

  // ------------------------------------------------------------------- pro

  void upgradeToPro() {
    _isPro = true;
    notifyListeners();
    _persist();
  }

  /// Scripts visible on the current tier.
  List<ScriptTemplate> get unlockedScripts =>
      _isPro ? kScriptVault : kScriptVault.where((s) => !s.isPro).toList();
}

/// Simple inherited access to the single [AppState] without a dependency.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}
