import 'package:coparentes/widgets/brand_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('segment + pill: identical height and top in action row',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: kBrandSegmentTapHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrandSegmentedControl(
                  width: 200,
                  selectedIndex: 0,
                  labels: const ['Miesiąc', 'Tydzień'],
                  onChanged: (_) {},
                ),
                const Spacer(),
                BrandPillButton(
                  label: 'Zmiana grafiku',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final segSize = tester.getSize(find.byType(BrandSegmentedControl));
    final pillSize = tester.getSize(find.byType(BrandPillButton));
    expect(segSize.height, kBrandSegmentTapHeight);
    expect(pillSize.height, kBrandSegmentTapHeight);

    final segTop = tester.getTopLeft(find.byType(BrandSegmentedControl)).dy;
    final pillTop = tester.getTopLeft(find.byType(BrandPillButton)).dy;
    expect(segTop, pillTop);

    final segBottom =
        tester.getBottomLeft(find.byType(BrandSegmentedControl)).dy;
    final pillBottom = tester.getBottomLeft(find.byType(BrandPillButton)).dy;
    expect(segBottom, pillBottom);
  });
}
