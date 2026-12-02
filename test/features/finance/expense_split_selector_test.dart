import 'package:coparentes/features/finance/widgets/expense_split_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _presets = <({String label, double ratio})>[
  (label: '50/50', ratio: 0.5),
  (label: '70/30', ratio: 0.7),
  (label: '80/20', ratio: 0.8),
  (label: '100/0', ratio: 1.0),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpSelector(
    WidgetTester tester, {
    required double splitRatio,
    required ValueChanged<double> onChanged,
    double? amount,
    String otherName = 'Marek',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        supportedLocales: const [Locale('pl'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ExpenseSplitSelector(
              splitRatio: splitRatio,
              onChanged: onChanged,
              amount: amount,
              otherParentFirstName: otherName,
              presets: _presets,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows all existing preset labels in dropdown', (tester) async {
    await pumpSelector(
      tester,
      splitRatio: 0.5,
      onChanged: (_) {},
      amount: 100,
    );

    await tester.tap(find.byType(DropdownButton<double>));
    await tester.pumpAndSettle();

    for (final label in ['50/50', '70/30', '80/20', '100/0']) {
      expect(find.text(label).hitTestable(), findsWidgets);
    }
    expect(find.text('0/100'), findsNothing);
    expect(find.text('ja 100%'), findsNothing);
  });

  testWidgets('selecting 100/0 keeps ratio 1.0 and updates preview', (
    tester,
  ) async {
    var ratio = 0.5;
    await pumpSelector(
      tester,
      splitRatio: ratio,
      onChanged: (v) => ratio = v,
      amount: 200,
    );

    expect(find.text('Twoja część'), findsOneWidget);
    expect(find.text('część Marek'), findsOneWidget);
    // 50/50 of 200 → 100 each
    expect(find.text('100,00 zł'), findsNWidgets(2));

    await tester.tap(find.byType(DropdownButton<double>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('100/0').last);
    await tester.pumpAndSettle();

    expect(ratio, 1.0);

    await pumpSelector(
      tester,
      splitRatio: ratio,
      onChanged: (v) => ratio = v,
      amount: 200,
    );
    // other 200, mine 0
    expect(find.text('0,00 zł'), findsOneWidget);
    expect(find.text('200,00 zł'), findsOneWidget);
  });

  testWidgets('live preview updates when amount changes', (tester) async {
    await pumpSelector(
      tester,
      splitRatio: 0.5,
      onChanged: (_) {},
      amount: 80,
    );
    expect(find.text('40,00 zł'), findsNWidgets(2));

    await pumpSelector(
      tester,
      splitRatio: 0.5,
      onChanged: (_) {},
      amount: 100,
    );
    expect(find.text('50,00 zł'), findsNWidgets(2));
  });
}
