import 'dart:typed_data';

import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/widgets/brand_widgets.dart';
import 'package:coparentes/widgets/floating_bottom_nav_shell.dart';
import 'package:coparentes/widgets/parent_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mac vs Linux raster diffs for Stage 1b goldens were ~0.12–0.38% in CI.
/// Prefer Linux baselines from `update-goldens`; tolerate small platform drift.
class _TolerantGoldenComparator extends LocalFileComparator {
  _TolerantGoldenComparator(super.testFile, {required this.maxDiffPercent});

  /// Allowed fraction of differing pixels (0.01 = 1%).
  final double maxDiffPercent;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed) {
      return true;
    }
    // diffPercent is a 0..1 fraction (CI Stage 1b saw ~0.0012–0.0038).
    final diff = result.diffPercent;
    if (diff != null && diff <= maxDiffPercent) {
      return true;
    }
    // Fall through to default failure (writes failure images).
    return super.compare(imageBytes, golden);
  }
}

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

  late GoldenFileComparator previousComparator;

  setUpAll(() {
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_1b_theme_widgets_test.dart'),
        maxDiffPercent: 0.01,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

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
        child: const SizedBox(
          height: 80,
          child: FloatingBottomNavShell(
            child: ParentBottomNavBar(
              currentIndex: 0,
              onTap: _noopTap,
              destinations: [
                ParentBottomNavDestination(
                  label: 'Start',
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard,
                ),
                ParentBottomNavDestination(
                  label: 'Czat',
                  icon: Icons.chat_bubble_outline,
                  activeIcon: Icons.chat_bubble,
                ),
                ParentBottomNavDestination(
                  label: 'Kalendarz',
                  icon: Icons.calendar_month_outlined,
                  activeIcon: Icons.calendar_month,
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
        child: const SizedBox(
          height: 80,
          child: FloatingBottomNavShell(
            child: ParentBottomNavBar(
              currentIndex: 1,
              onTap: _noopTap,
              destinations: [
                ParentBottomNavDestination(
                  label: 'Start',
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard,
                ),
                ParentBottomNavDestination(
                  label: 'Czat',
                  icon: Icons.chat_bubble_outline,
                  activeIcon: Icons.chat_bubble,
                ),
                ParentBottomNavDestination(
                  label: 'Kalendarz',
                  icon: Icons.calendar_month_outlined,
                  activeIcon: Icons.calendar_month,
                ),
              ],
            ),
          ),
        ),
      );
    });
  });
}

void _noopTap(int _) {}
