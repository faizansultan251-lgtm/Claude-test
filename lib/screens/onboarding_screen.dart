import 'package:flutter/material.dart';

import '../models/script_template.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/aurora_background.dart';
import '../widgets/brew_logo.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/tilt_card.dart';

/// Three-step onboarding ending in the "aha!" moment: a personalized cold
/// outreach script for the user's dream company, ready to copy.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    _pageController.nextPage(
      duration: BrewMotion.medium,
      curve: BrewMotion.glide,
    );
  }

  String get _firstName {
    final raw = _nameController.text.trim();
    return raw.isEmpty ? '' : raw.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AuroraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              _ProgressDots(page: _page),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (p) => setState(() => _page = p),
                  children: [
                    _WelcomePage(onNext: _next),
                    _NamePage(controller: _nameController, onNext: _next),
                    _DreamCompanyPage(
                      companyController: _companyController,
                      firstName: _firstName,
                      onFinish: () {
                        AppScope.of(context).completeOnboarding(
                          name: _nameController.text,
                          company: _companyController.text,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final active = i == page;
        return AnimatedContainer(
          duration: BrewMotion.medium,
          curve: BrewMotion.glide,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            gradient: active ? BrewColors.sunrise : null,
            color: active ? null : Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Entrance(child: Center(child: BrewLogo(size: 96))),
          const SizedBox(height: 28),
          const Entrance(
            delay: Duration(milliseconds: 150),
            child: Text(
              'Never drop a\nfollow-up again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 34,
                height: 1.15,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Entrance(
            delay: Duration(milliseconds: 300),
            child: Text(
              'Track every cold message, coffee chat and '
              'thank-you note — and get nudged at exactly '
              'the right moment.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: BrewColors.textSecondary,
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 40),
          Entrance(
            delay: const Duration(milliseconds: 450),
            child: GradientButton(
              label: 'Get started',
              icon: Icons.arrow_forward_rounded,
              onPressed: onNext,
            ),
          ),
        ],
      ),
    );
  }
}

class _NamePage extends StatefulWidget {
  const _NamePage({required this.controller, required this.onNext});

  final TextEditingController controller;
  final VoidCallback onNext;

  @override
  State<_NamePage> createState() => _NamePageState();
}

class _NamePageState extends State<_NamePage> {
  @override
  Widget build(BuildContext context) {
    final hasName = widget.controller.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Entrance(
            child: Text(
              'First things first —\nwhat\'s your name?',
              style: TextStyle(
                fontSize: 30,
                height: 1.2,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Entrance(
            delay: Duration(milliseconds: 150),
            child: Text(
              'We\'ll sign your outreach scripts with it.',
              style: TextStyle(color: BrewColors.textSecondary, fontSize: 15),
            ),
          ),
          const SizedBox(height: 28),
          Entrance(
            delay: const Duration(milliseconds: 250),
            child: TextField(
              controller: widget.controller,
              textCapitalization: TextCapitalization.words,
              autofocus: false,
              style: const TextStyle(fontSize: 18),
              decoration: const InputDecoration(hintText: 'e.g. Jordan Lee'),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (widget.controller.text.trim().isNotEmpty) widget.onNext();
              },
            ),
          ),
          const SizedBox(height: 28),
          Entrance(
            delay: const Duration(milliseconds: 350),
            child: GradientButton(
              label: 'Continue',
              icon: Icons.arrow_forward_rounded,
              onPressed: hasName ? widget.onNext : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _DreamCompanyPage extends StatefulWidget {
  const _DreamCompanyPage({
    required this.companyController,
    required this.firstName,
    required this.onFinish,
  });

  final TextEditingController companyController;
  final String firstName;
  final VoidCallback onFinish;

  @override
  State<_DreamCompanyPage> createState() => _DreamCompanyPageState();
}

class _DreamCompanyPageState extends State<_DreamCompanyPage> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final company = widget.companyController.text.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          const Entrance(
            child: Text(
              'What\'s your\ndream company?',
              style: TextStyle(
                fontSize: 30,
                height: 1.2,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Entrance(
            delay: Duration(milliseconds: 150),
            child: Text(
              'We\'ll brew you a cold-outreach script for it — instantly.',
              style: TextStyle(color: BrewColors.textSecondary, fontSize: 15),
            ),
          ),
          const SizedBox(height: 24),
          Entrance(
            delay: const Duration(milliseconds: 250),
            child: TextField(
              controller: widget.companyController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 18),
              decoration:
                  const InputDecoration(hintText: 'e.g. Alētheia Capital'),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 20),
          if (!_revealed)
            Entrance(
              delay: const Duration(milliseconds: 350),
              child: GradientButton(
                label: 'Brew my script',
                icon: Icons.auto_awesome_rounded,
                onPressed: company.isEmpty
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        setState(() => _revealed = true);
                      },
              ),
            ),
          if (_revealed) ...[
            Entrance(
              child: TiltCard(
                child: GlassCard(
                  glow: BrewColors.amber,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: BrewColors.gold,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'YOUR $company OPENER'.toUpperCase(),
                            style: const TextStyle(
                              color: BrewColors.gold,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        dreamCompanyScript(company, widget.firstName),
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.55,
                          color: BrewColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => copyToClipboard(
                            context,
                            dreamCompanyScript(company, widget.firstName),
                          ),
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: BrewColors.amber,
                          ),
                          label: const Text(
                            'Copy script',
                            style: TextStyle(
                              color: BrewColors.amber,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Entrance(
              delay: const Duration(milliseconds: 200),
              child: GradientButton(
                label: 'Start brewing',
                icon: Icons.local_cafe_rounded,
                onPressed: widget.onFinish,
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
