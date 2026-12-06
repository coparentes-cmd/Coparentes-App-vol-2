import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/widgets/animated_forward_arrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders forward arrow icon in brand color', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: AnimatedForwardArrow(
              color: BrandTokens.brand,
              playToken: 0,
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    final icon = tester.widget<Icon>(find.byIcon(Icons.arrow_forward));
    expect(icon.color, BrandTokens.brand);
  });

  testWidgets('playToken bump runs without throwing', (tester) async {
    var token = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  AnimatedForwardArrow(playToken: token),
                  TextButton(
                    onPressed: () => setState(() => token++),
                    child: const Text('go'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
  });
}
