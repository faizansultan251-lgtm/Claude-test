import 'package:flutter/material.dart';

import '../theme.dart';

enum VaultCategory {
  outreach('Cold Outreach', Icons.send_rounded, BrewColors.blue),
  followUp('Follow-Ups', Icons.replay_rounded, BrewColors.amber),
  thankYou('Thank-Yous', Icons.favorite_rounded, BrewColors.rose),
  interviewPrep('Interview Prep', Icons.psychology_rounded, BrewColors.violet);

  const VaultCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class ScriptTemplate {
  const ScriptTemplate({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    this.isPro = false,
  });

  final String id;
  final String title;

  /// May contain `{name}`, `{company}`, `{role}`, `{you}` placeholders.
  final String body;
  final VaultCategory category;
  final bool isPro;

  String personalize({
    String name = '[Name]',
    String company = '[Company]',
    String role = '[Role]',
    String you = '[Your name]',
  }) =>
      body
          .replaceAll('{name}', name)
          .replaceAll('{company}', company)
          .replaceAll('{role}', role)
          .replaceAll('{you}', you);
}

/// The Script Vault — the proprietary value.
/// The first three are free; the rest are Pro.
const List<ScriptTemplate> kScriptVault = [
  ScriptTemplate(
    id: 'cold-classic',
    title: 'The Classic Cold Open',
    category: VaultCategory.outreach,
    body:
        'Hi {name} — I\'m a student really interested in {company}. Your path '
        'to {role} stood out to me, and I\'d love to hear how you broke in. '
        'Would you be open to a quick 15-minute coffee chat in the next week '
        'or two? Happy to work around your schedule!',
  ),
  ScriptTemplate(
    id: 'follow-up-5day',
    title: 'The 5-Day Circle-Back',
    category: VaultCategory.followUp,
    body:
        'Hi {name} — just floating this back to the top of your inbox! I know '
        'things get busy at {company}. Still would love 15 minutes to hear '
        'about your experience whenever works for you. Thanks so much!',
  ),
  ScriptTemplate(
    id: 'thank-you-24h',
    title: 'The 24-Hour Thank-You',
    category: VaultCategory.thankYou,
    body:
        'Hi {name} — thank you again for taking the time to chat today! Your '
        'advice on breaking into {company} was incredibly helpful, especially '
        'your point about owning the story behind my resume. I\'ll keep you '
        'posted on my progress — hope we can stay in touch!',
  ),
  ScriptTemplate(
    id: 'cold-alumni',
    title: 'The Alumni Angle',
    category: VaultCategory.outreach,
    isPro: true,
    body:
        'Hi {name} — fellow [School] grad here! I saw you\'re a {role} at '
        '{company} and I\'m recruiting for the same path. Would you have 15 '
        'minutes for a coffee chat? I\'d love to hear what you wish you knew '
        'when you were in my seat. Go [Mascot]!',
  ),
  ScriptTemplate(
    id: 'cold-referral',
    title: 'The Warm Referral',
    category: VaultCategory.outreach,
    isPro: true,
    body:
        'Hi {name} — [Mutual contact] suggested I reach out to you. I\'m '
        'exploring {role} roles at {company} and they said you\'d be the best '
        'person to learn from. Could I grab 15 minutes on your calendar?',
  ),
  ScriptTemplate(
    id: 'follow-up-value',
    title: 'The Value-Add Nudge',
    category: VaultCategory.followUp,
    isPro: true,
    body:
        'Hi {name} — I came across [article/deal relevant to their work] and '
        'immediately thought of {company}. Curious what your take is! Also '
        'still hoping to steal 15 minutes for that coffee chat when your '
        'schedule opens up.',
  ),
  ScriptTemplate(
    id: 'thank-you-referral',
    title: 'The Thank-You + Referral Ask',
    category: VaultCategory.thankYou,
    isPro: true,
    body:
        'Hi {name} — thanks again for the chat! One quick ask: as I apply to '
        '{company}, is there anyone else on the team you\'d recommend I speak '
        'with? I want to make sure I understand the role from every angle. '
        'Grateful for your help!',
  ),
  ScriptTemplate(
    id: 'prep-story',
    title: '"Walk Me Through Your Resume"',
    category: VaultCategory.interviewPrep,
    isPro: true,
    body:
        'Structure: 1) Hook — one line on who you are. 2) Three beats — each '
        'experience framed as "situation, what I did, what it taught me about '
        'wanting {role}." 3) Land the plane — "and that\'s why I\'m here '
        'talking to {company}." Keep it under 90 seconds. Practice out loud '
        'three times.',
  ),
  ScriptTemplate(
    id: 'prep-questions',
    title: '5 Questions That Impress',
    category: VaultCategory.interviewPrep,
    isPro: true,
    body:
        '1) What separates the analysts you promote from the ones you don\'t? '
        '2) What\'s the hardest part of {company}\'s culture to adjust to? '
        '3) What did you learn in your first 90 days that surprised you? '
        '4) How does the team celebrate wins? '
        '5) What would make someone in my seat a no-brainer hire?',
  ),
  ScriptTemplate(
    id: 'prep-ai-prompt',
    title: 'The Mock-Interview AI Prompt',
    category: VaultCategory.interviewPrep,
    isPro: true,
    body:
        'Paste into your AI tool: "Act as a {role} interviewer at {company}. '
        'Run a 20-minute behavioral interview, one question at a time. After '
        'each answer, score me 1–10 on structure, specificity, and energy, '
        'and show me a stronger version of my answer before moving on."',
  ),
];

/// Builds the personalized dream-company script used in onboarding.
String dreamCompanyScript(String company, String firstName) {
  final name = firstName.isEmpty ? 'there' : firstName;
  return 'Hi [Name] — my name is $name, and $company is genuinely my '
      'dream place to start my career. I\'ve followed the team\'s work and '
      'I\'d love to hear how you got your start there. Would you be open to '
      'a quick 15-minute coffee chat? I promise to come prepared and respect '
      'your time. Thank you!';
}
