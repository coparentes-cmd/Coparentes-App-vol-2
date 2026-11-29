import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/widgets/brand_widgets.dart';
import 'package:coparentes/widgets/floating_bottom_nav_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpGolden(
  WidgetTester tester, {
  required double width,
  required double textScale,
  required Widget child,
  required String name,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: Size(width, 844),
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        theme: AppTheme.buildLight(BrandTokens.action),
        home: Scaffold(
          backgroundColor: BrandTokens.bg,
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('stage_1b/$name.png'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Stage 1b theme goldens', () {
    testWidgets('brand card + buttons 390@1.0', (tester) async {
      await _pumpGolden(
        tester,
        width: 390,
        textScale: 1.0,
        name: 'card_buttons_390_1_0',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrandCard(
              child: Text(
                'Karta brandowa',
                style: TextStyle(color: BrandTokens.ink),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () {}, child: const Text('Akceptuj')),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () {}, child: const Text('Odrzuć')),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Kwota',
                hintText: '0,00',
              ),
            ),
          ],
        ),
      );
    });

    testWidgets('brand card + buttons 360@2.0', (tester) async {
      await _pumpGolden(
        tester,
        width: 360,
        textScale: 2.0,
        name: 'card_buttons_360_2_0',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrandCard(
              child: Text(
                'Karta brandowa',
                style: TextStyle(color: BrandTokens.ink),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () {}, child: const Text('Akceptuj')),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () {}, child: const Text('Odrzuć')),
          ],
        ),
      );
    });

    testWidgets('nav shell 390@1.0', (tester) async {
      await _pumpGolden(
        tester,
        width: 390,
        textScale: 1.0,
        name: 'nav_shell_390_1_0',
        child: SizedBox(
          height: 80,
          child: FloatingBottomNavShell(
            child: BottomNavigationBar(
              currentIndex: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  label: 'Start',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble_outline),
                  label: 'Czat',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_month_outlined),
                  label: 'Kalendarz',
                ),
              ],
            ),
          ),
        ),
      );
    });

    testWidgets('nav shell 430@1.3', (tester) async {
      await _pumpGolden(
        tester,
        width: 430,
        textScale: 1.3,
        name: 'nav_shell_430_1_3',
        child: SizedBox(
          height: 80,
          child: FloatingBottomNavShell(
            child: BottomNavigationBar(
              currentIndex: 1,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  label: 'Start',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble_outline),
                  label: 'Czat',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_month_outlined),
                  label: 'Kalendarz',
                ),
              ],
            ),
          ),
        ),
      );
    });
  });
}
