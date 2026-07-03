import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: BrewColors.ink,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(BrewApp(state: AppState()));
}

class BrewApp extends StatefulWidget {
  const BrewApp({super.key, required this.state});

  final AppState state;

  @override
  State<BrewApp> createState() => _BrewAppState();
}

class _BrewAppState extends State<BrewApp> {
  @override
  void initState() {
    super.initState();
    widget.state.load();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: MaterialApp(
        title: 'Brew — Coffee Chat CRM',
        debugShowCheckedModeBanner: false,
        theme: BrewTheme.dark(),
        home: const _Root(),
      ),
    );
  }
}

/// Splash → onboarding (first run) → home, with cinematic fades between.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    final Widget screen;
    if (!_splashDone || !state.loaded) {
      screen = SplashScreen(
        onFinished: () => setState(() => _splashDone = true),
      );
    } else if (!state.onboarded) {
      screen = const OnboardingScreen();
    } else {
      screen = const HomeShell();
    }

    return AnimatedSwitcher(
      duration: BrewMotion.slow,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(
        key: ValueKey(screen.runtimeType),
        child: screen,
      ),
    );
  }
}
