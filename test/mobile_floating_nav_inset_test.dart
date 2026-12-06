import 'package:coparentes/theme/app_tokens.dart';
import 'package:coparentes/widgets/floating_bottom_nav_shell.dart';
import 'package:coparentes/widgets/parent_tab_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Layout / scroll clearance under the floating phone nav.
/// (Significantly different from cookie isolation tests.)
void main() {
  testWidgets('floating nav capsule height stays compact (not Material 80+)',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          extendBody: true,
          body: const SizedBox.expand(),
          bottomNavigationBar: FloatingBottomNavShell(
            child: BottomNavigationBar(
              currentIndex: 0,
              onTap: (_) {},
              type: BottomNavigationBarType.fixed,
              showSelectedLabels: false,
              showUnselectedLabels: false,
              selectedFontSize: 0,
              unselectedFontSize: 0,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'A'),
                BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'B'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.calendar_month), label: 'C'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final shellSize = tester.getSize(find.byType(FloatingBottomNavShell));
    expect(FloatingBottomNavShell.barHeight, 56);
    expect(shellSize.height, lessThan(90));
    expect(shellSize.height, greaterThanOrEqualTo(56));
  });

  testWidgets('contentBottomInset stays bounded and clears home-indicator',
      (tester) async {
    late double inset;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(bottom: 34),
          viewPadding: EdgeInsets.only(bottom: 34),
        ),
        child: Builder(
          builder: (context) {
            inset = FloatingBottomNavShell.contentBottomInset(context);
            return const SizedBox();
          },
        ),
      ),
    );

    final expectedMin =
        FloatingBottomNavShell.barHeight + AppSpace.navMargin + 34;
    expect(inset, greaterThanOrEqualTo(expectedMin));
    // Old formula was 80 + 14 + safe + 28 ≈ 156; keep new budget tighter.
    expect(inset, lessThan(130));
    expect(inset, lessThan(80 + AppSpace.navMargin + 34 + 28));
  });

  testWidgets('composeBottomClearance drops to 0 while keyboard is open',
      (tester) async {
    late double withKeyboard;
    late double withoutKeyboard;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(bottom: 34),
          viewPadding: EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.only(bottom: 300),
        ),
        child: Builder(
          builder: (context) {
            withKeyboard =
                FloatingBottomNavShell.composeBottomClearance(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(withKeyboard, 0);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(bottom: 34),
          viewPadding: EdgeInsets.only(bottom: 34),
        ),
        child: Builder(
          builder: (context) {
            withoutKeyboard =
                FloatingBottomNavShell.composeBottomClearance(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(
      withoutKeyboard,
      FloatingBottomNavShell.barHeight + AppSpace.navMargin + 34 + 10,
    );
  });

  testWidgets(
      'home-style CustomScrollView can scroll past last card above floating nav',
      (tester) async {
    const bottomPad = 100.0;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 700),
            padding: EdgeInsets.only(bottom: bottomPad),
          ),
          child: Scaffold(
            extendBody: true,
            body: ParentTabScaffold(
              title: 'Home',
              body: Builder(
                builder: (context) {
                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.paddingOf(context).bottom,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            for (var i = 0; i < 12; i++)
                              SizedBox(
                                height: 120,
                                child: Text('row-$i'),
                              ),
                            const SizedBox(
                              height: 40,
                              child: Center(child: Text('FEED-END')),
                            ),
                          ]),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            bottomNavigationBar: FloatingBottomNavShell(
              child: BottomNavigationBar(
                currentIndex: 0,
                onTap: (_) {},
                type: BottomNavigationBarType.fixed,
                showSelectedLabels: false,
                showUnselectedLabels: false,
                selectedFontSize: 0,
                unselectedFontSize: 0,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home), label: 'H'),
                  BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'C'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pumpAndSettle();

    expect(find.text('FEED-END'), findsOneWidget);
    final endRect = tester.getRect(find.text('FEED-END'));
    final navTop = tester.getTopLeft(find.byType(FloatingBottomNavShell)).dy;
    // Padded scroll content must clear the floating capsule.
    expect(endRect.bottom, lessThanOrEqualTo(navTop + 1));
  });
}
