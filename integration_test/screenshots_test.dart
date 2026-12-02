import 'package:coparentes/main.dart' as app;
import 'package:coparentes/screens/auth/paywall_screen.dart';
import 'package:coparentes/screens/auth/subscription_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('stage 0c screenshot navigation set (demo mode)', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Start in auth screen -> open demo selector -> choose parentA demo.
    await _tapByTextIfPresent(tester, 'Tryb demo');
    await tester.pumpAndSettle();
    await _tapByTextIfPresent(tester, 'Anna — matka');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    await _recordShot('start_parent');

    // Stage R2 — paywall / subscription harness (demo has no entitlement UI path;
    // trial banner stays hidden in demo — covered by goldens only).
    await _pushIfNavigator(tester, const PaywallScreen());
    await _recordShot('paywall_locked');
    await _popIfNavigator(tester);
    await _pushIfNavigator(tester, const SubscriptionScreen());
    await _recordShot('subscription_screen');
    await _popIfNavigator(tester);

    // Stage 6b — parent Settings hub + Rodzina group.
    await _tapByIconIfPresent(tester, Icons.settings_outlined);
    await tester.pumpAndSettle();
    await _recordShot('settings_main');
    await _tapByTextIfPresent(tester, 'Rodzina');
    await tester.pumpAndSettle();
    await _recordShot('settings_family');
    await _tapByTextIfPresent(tester, '← Ustawienia');
    await tester.pumpAndSettle();
    // Stage R1 — Raporty group (parents only).
    await _tapByTextIfPresent(tester, 'Raporty');
    await tester.pumpAndSettle();
    await _recordShot('settings_reports');
    await _tapByTextIfPresent(tester, '← Ustawienia');
    await tester.pumpAndSettle();
    await _tapByTextIfPresent(tester, '← Wróć');
    await tester.pumpAndSettle();

    await _tapByIconIfPresent(tester, Icons.calendar_month_outlined);
    await tester.pumpAndSettle();
    await _recordShot('calendar_month');

    await _tapByTextIfPresent(tester, 'Tydzień');
    await tester.pumpAndSettle();
    await _recordShot('calendar_week');

    await _tapByTextIfPresent(tester, 'Dzień');
    await tester.pumpAndSettle();
    await _recordShot('calendar_day_panel');

    await _tapByIconIfPresent(tester, Icons.account_balance_wallet_outlined);
    await tester.pumpAndSettle();
    await _recordShot('finance_overview');

    // Stage 4 overview: "Wszystkie" opens the expense list (no Saldo/Wydatki tabs).
    await _tapByTextIfPresent(tester, 'Wszystkie');
    await tester.pumpAndSettle();
    await _recordShot('finance_list');

    await _tapByTextIfPresent(tester, 'Przegląd');
    await tester.pumpAndSettle();
    await _tapByTextIfPresent(tester, 'Dodaj');
    await tester.pumpAndSettle();
    await _recordShot('finance_add_sheet');

    // Back to auth for registration-step captures.
    await _tapByTextIfPresent(tester, 'Zmień profil');
    await tester.pumpAndSettle();
    await _tapByTextIfPresent(tester, 'Tak, zmień');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    await _tapByTextIfPresent(tester, 'Rejestracja');
    await tester.pumpAndSettle();
    await _recordShot('registration_step_1');

    await _tapByTextIfPresent(tester, 'Dalej');
    await tester.pumpAndSettle();
    await _recordShot('registration_step_2');

    await _tapByTextIfPresent(tester, 'Dalej');
    await tester.pumpAndSettle();
    await _recordShot('registration_step_3');

    await _tapByTextIfPresent(tester, 'Dalej');
    await tester.pumpAndSettle();
    await _recordShot('registration_step_4');

    // Child dashboard capture (demo role).
    await _tapByTextIfPresent(tester, 'Logowanie');
    await tester.pumpAndSettle();
    await _tapByTextIfPresent(tester, 'Tryb demo');
    await tester.pumpAndSettle();
    await _tapByTextIfPresent(tester, 'Franek — dziecko');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await _recordShot('child_dashboard_today');
  });
}

Future<void> _tapByTextIfPresent(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) return;
  await tester.tap(finder.first);
}

Future<void> _tapByIconIfPresent(WidgetTester tester, IconData icon) async {
  final finder = find.byIcon(icon);
  if (finder.evaluate().isEmpty) return;
  await tester.tap(finder.first);
}

Future<void> _pushIfNavigator(WidgetTester tester, Widget page) async {
  final navFinder = find.byType(Navigator);
  if (navFinder.evaluate().isEmpty) return;
  final nav = tester.state<NavigatorState>(navFinder.first);
  await nav.push<void>(MaterialPageRoute<void>(builder: (_) => page));
  await tester.pumpAndSettle();
}

Future<void> _popIfNavigator(WidgetTester tester) async {
  final navFinder = find.byType(Navigator);
  if (navFinder.evaluate().isEmpty) return;
  final nav = tester.state<NavigatorState>(navFinder.first);
  if (!nav.canPop()) return;
  nav.pop();
  await tester.pumpAndSettle();
}

Future<void> _recordShot(String name) async {
  // Placeholder for CI screenshot command wiring (Stage 0c baseline script).
  // Real image capture is executed by CI job configuration in later release steps.
  expect(name, isNotEmpty);
}
