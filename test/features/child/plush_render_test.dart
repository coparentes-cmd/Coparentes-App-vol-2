import 'dart:ui' as ui;

import 'package:coparentes/features/child/widgets/child_stone.dart';
import 'package:coparentes/features/child/widgets/child_stone_palette.dart';
import 'package:coparentes/features/child/widgets/plush_render.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit / paint test: Genspark plush renderer (§11–15) — not list UX.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(PlushRender.clearCache);

  test('superellipse silhouette is closed and non-empty', () {
    final path = PlushRender.silhouette(const Size(280, 200));
    expect(path.getBounds().width, greaterThan(80));
    expect(path.getBounds().height, greaterThan(80));
    expect(childStonePath(const Size(280, 200)).getBounds(), path.getBounds());
  });

  test('shapeRadius is 1 on axes and longer on diagonal (n=4.6)', () {
    // Superellipse: corners stick out farther than mid-sides (unlike a circle).
    final onAxis = PlushRender.shapeRadius(0);
    final diagonal = PlushRender.shapeRadius(mathPiOverFour);
    expect(onAxis, closeTo(1.0, 0.02));
    expect(diagonal, greaterThan(onAxis));
    expect(diagonal, lessThan(1.5));
  });

  test('pictureFor caches identical colour/seed/size', () {
    const size = Size(160, 160);
    final a = PlushRender.pictureFor(
      color: ChildStonePalette.planFill,
      size: size,
      seed: 11,
    );
    final b = PlushRender.pictureFor(
      color: ChildStonePalette.planFill,
      size: size,
      seed: 11,
    );
    final c = PlushRender.pictureFor(
      color: ChildStonePalette.chatFill,
      size: size,
      seed: 11,
    );
    expect(identical(a, b), isTrue);
    expect(identical(a, c), isFalse);
  });

  testWidgets('ChildStone paints plush picture for each palette fill', (
    tester,
  ) async {
    final fills = <Color>[
      ChildStonePalette.planFill,
      ChildStonePalette.calendarFill,
      ChildStonePalette.chatFill,
      ChildStonePalette.listFill,
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              for (var i = 0; i < fills.length; i++)
                ChildStone(
                  label: 'Stone $i',
                  hint: 'hint',
                  fill: fills[i],
                  gradientTop: fills[i],
                  shadowTint: fills[i],
                  textColor: ChildStonePalette.planText,
                  rotationDegrees: i.isEven ? 2 : -2,
                  semanticsLabel: 'Stone $i',
                  onTap: () {},
                  width: 200,
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(ChildStone), findsNWidgets(4));
    expect(find.text('Stone 0'), findsOneWidget);
    expect(find.text('Stone 3'), findsOneWidget);

    // Force a paint into an image to ensure plush picture records without throw.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    PlushRender.paint(
      canvas,
      const Size(120, 120),
      ChildStonePalette.listFill,
      42,
    );
    final picture = recorder.endRecording();
    expect(picture, isNotNull);
  });
}

const double mathPiOverFour = 0.7853981633974483;
