import 'dart:ui' as ui;

import 'package:coparentes/features/child/widgets/child_stone.dart';
import 'package:coparentes/features/child/widgets/plush_fur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PlushRandom is deterministic for a seed', () {
    final a = PlushRandom(0xFFFED2BF);
    final b = PlushRandom(0xFFFED2BF);
    for (var i = 0; i < 1000; i++) {
      final v = a.next();
      expect(v, b.next());
      expect(v, inInclusiveRange(0.0, 1.0));
    }
    expect(PlushRandom(1).next(), isNot(PlushRandom(2).next()));
  });

  test('plush stone and carpet paint without errors', () {
    const size = Size(300, 216);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    paintPlushShape(
      canvas,
      size,
      childStonePath(size),
      base: const Color(0xFFFED2BF),
      lightTint: const Color(0xFFFEDBCC),
      seed: 7,
    );
    paintPlushCarpet(canvas, const Size(390, 844), const Color(0xFF115A51));
    final picture = recorder.endRecording();
    expect(picture, isNotNull);
    picture.dispose();
  });

  test('PlushPictureCache returns the same picture for the same key', () {
    var draws = 0;
    void draw(Canvas c) => draws++;
    final p1 = PlushPictureCache.obtain('test', const Size(10, 10), draw);
    final p2 = PlushPictureCache.obtain('test', const Size(10, 10), draw);
    expect(identical(p1, p2), isTrue);
    expect(draws, 1);
  });
}
