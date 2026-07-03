import 'package:coffee_chat_crm/main.dart';
import 'package:coffee_chat_crm/screens/onboarding_screen.dart';
import 'package:coffee_chat_crm/screens/splash_screen.dart';
import 'package:coffee_chat_crm/services/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The aurora/logo animations loop forever, so `pumpAndSettle` would never
/// return. Advance time explicitly instead.
Future<void> settle(WidgetTester tester,
    {Duration total = const Duration(milliseconds: 1600)}) async {
  const step = Duration(milliseconds: 100);
  var elapsed = Duration.zero;
  while (elapsed < total) {
    await tester.pump(step);
    elapsed += step;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('boots into splash, then onboarding on first run',
      (tester) async {
    await tester.pumpWidget(BrewApp(state: AppState()));
    expect(find.byType(SplashScreen), findsOneWidget);

    // Let the splash timer elapse and the fade complete.
    await settle(tester, total: const Duration(milliseconds: 3200));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('onboarding walks to the dream-company script', (tester) async {
    await tester.pumpWidget(BrewApp(state: AppState()));
    await settle(tester, total: const Duration(milliseconds: 3200));

    await tester.tap(find.text('Get started'));
    await settle(tester);

    await tester.enterText(find.byType(TextField).first, 'Jordan Lee');
    await settle(tester, total: const Duration(milliseconds: 400));
    await tester.tap(find.text('Continue'));
    await settle(tester);

    await tester.enterText(find.byType(TextField).last, 'Alētheia Capital');
    await settle(tester, total: const Duration(milliseconds: 400));
    await tester.tap(find.text('Brew my script'));
    await settle(tester);

    // The aha moment: a personalized script and the copy affordance.
    expect(find.textContaining('Alētheia Capital'), findsWidgets);
    expect(find.text('Copy script'), findsOneWidget);
    expect(find.text('Start brewing'), findsOneWidget);
  });

  testWidgets('home shell: dashboard, tabs, and adding a contact',
      (tester) async {
    final state = AppState();
    await tester.pumpWidget(BrewApp(state: state));
    await settle(tester, total: const Duration(milliseconds: 400));
    state.completeOnboarding(name: 'Jordan Lee', company: 'Alētheia Capital');
    await settle(tester, total: const Duration(milliseconds: 3200));

    // Dashboard is home.
    expect(find.text('Your pipeline'), findsOneWidget);
    expect(find.text('The funnel'), findsOneWidget);

    // Rolodex tab, empty state → add a contact through the sheet.
    await tester.tap(find.text('Rolodex'));
    await settle(tester);
    expect(find.text('Your Rolodex is empty'), findsOneWidget);

    await tester.tap(find.text('Add your first contact'));
    await settle(tester);
    expect(find.text('New contact'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Avery Chen');
    await settle(tester, total: const Duration(milliseconds: 400));
    await tester.tap(find.text('Add to Rolodex'));
    await settle(tester);

    expect(find.text('Avery Chen'), findsOneWidget);
    expect(state.contacts.length, 1);

    // Alerts tab shows the caught-up empty state.
    await tester.tap(find.text('Alerts'));
    await settle(tester);
    expect(find.text('All caught up'), findsOneWidget);

    // Vault tab renders free scripts, and locked Pro ones further down —
    // scrolling over a card must still work despite the tilt effect.
    await tester.tap(find.text('Vault'));
    await settle(tester);
    expect(find.text('Script Vault'), findsOneWidget);
    expect(find.text('The Classic Cold Open'), findsOneWidget);

    await tester.drag(
      find.text('The Classic Cold Open'),
      const Offset(0, -900),
    );
    await settle(tester);
    expect(find.text('Unlock with Pro'), findsWidgets);
  });
}
