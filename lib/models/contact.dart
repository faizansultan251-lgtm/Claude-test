import 'package:flutter/material.dart';

import '../theme.dart';

/// Pipeline stages, in funnel order.
enum ContactStatus {
  toContact('To Contact', Icons.radio_button_unchecked, BrewColors.textFaint),
  coldMessageSent('Cold Message Sent', Icons.send_rounded, BrewColors.blue),
  chatScheduled('Chat Scheduled', Icons.event_rounded, BrewColors.violet),
  chatCompleted('Chat Completed', Icons.local_cafe_rounded, BrewColors.amber),
  followedUp('Followed Up', Icons.verified_rounded, BrewColors.mint);

  const ContactStatus(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class Contact {
  Contact({
    required this.id,
    required this.name,
    required this.company,
    required this.role,
    this.linkedInUrl = '',
    this.status = ContactStatus.toContact,
    DateTime? statusUpdatedAt,
    this.chatAt,
    this.notes = '',
    DateTime? createdAt,
  })  : statusUpdatedAt = statusUpdatedAt ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String name;
  String company;
  String role;
  String linkedInUrl;
  ContactStatus status;

  /// When [status] last changed — drives the smart-alert rules.
  DateTime statusUpdatedAt;

  /// Scheduled coffee chat, when status is [ContactStatus.chatScheduled].
  DateTime? chatAt;
  String notes;
  final DateTime createdAt;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'))
      ..removeWhere((p) => p.isEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// True once any outreach has happened (past "To Contact").
  bool get outreachSent => status != ContactStatus.toContact;

  /// True if the contact ever responded (reached scheduling or beyond).
  bool get responded => status.index >= ContactStatus.chatScheduled.index;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'company': company,
        'role': role,
        'linkedInUrl': linkedInUrl,
        'status': status.name,
        'statusUpdatedAt': statusUpdatedAt.toIso8601String(),
        'chatAt': chatAt?.toIso8601String(),
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        company: json['company'] as String? ?? '',
        role: json['role'] as String? ?? '',
        linkedInUrl: json['linkedInUrl'] as String? ?? '',
        status: ContactStatus.values.asNameMap()[json['status']] ??
            ContactStatus.toContact,
        statusUpdatedAt:
            DateTime.tryParse(json['statusUpdatedAt'] as String? ?? '') ??
                DateTime.now(),
        chatAt: DateTime.tryParse(json['chatAt'] as String? ?? ''),
        notes: json['notes'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
