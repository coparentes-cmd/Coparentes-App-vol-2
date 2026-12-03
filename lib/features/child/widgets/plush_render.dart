import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Procedural plush / faux-fur renderer (Genspark Coparentes onboarding doc §11–15).
///
/// Layers: (1) soft under-halo (2) dark undercoat (3) volume (4) radial strands
/// (5) tip sheen (6) lower-right occlusion. Geometry = superellipse `n ≈ 4.6`.
/// Paint once into a [ui.Picture] and reuse — never rebuild strands every frame.
abstract final class PlushRender {
  static const double exp = 4.6;

  static final Map<String, ui.Picture> _cache = <String, ui.Picture>{};

  static ui.Picture pictureFor({
    required Color color,
    required Size size,
    required int seed,
  }) {
    final key =
        '${color.toARGB32()}_${seed}_${size.width.round()}x${size.height.round()}';
    return _cache.putIfAbsent(
      key,
      () => _record(color: color, size: size, seed: seed),
    );
  }

  static void clearCache() => _cache.clear();

  static ui.Picture _record({
    required Color color,
    required Size size,
    required int seed,
  }) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    paint(canvas, size, color, seed);
    return recorder.endRecording();
  }

  /// Paint plush body into [size] (logical px). Origin top-left.
  static void paint(Canvas canvas, Size size, Color hex, int seed) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final a = math.min(w, h) * 0.42;
    final base = hex;
    final black = const Color(0xFF000000);
    final white = const Color(0xFFFFFFFF);

    var s = seed == 0 ? 1 : seed;
    double rnd() {
      s = (s * 1664525 + 1013904223) & 0xFFFFFFFF;
      return s / 4294967296;
    }

    // (1) Soft under-halo (kłak pod formą).
    final halo = Paint()
      ..color = Color.lerp(base, white, 0.25)!.withValues(alpha: 0.9)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(2, a * 0.14));
    canvas.drawPath(_superPath(cx, cy, a * 1.05), halo);

    // (2) Undercoat.
    canvas.drawPath(
      _superPath(cx, cy, a),
      Paint()..color = Color.lerp(base, black, 0.45)!,
    );

    // (3) Volume — light from top-left.
    canvas.save();
    canvas.clipPath(_superPath(cx, cy, a * 1.01));
    final vol = Paint()
      ..shader = ui.Gradient.radial(
        Offset(cx - a * 0.32, cy - a * 0.38),
        a * 1.22,
        [
          Color.lerp(base, white, 0.32)!,
          Color.lerp(base, white, 0.05)!,
          Color.lerp(base, black, 0.14)!,
          Color.lerp(base, black, 0.38)!,
        ],
        const [0.0, 0.40, 0.72, 1.0],
      );
    canvas.drawRect(Offset.zero & size, vol);
    canvas.restore();

    // (4) Strands — two passes (dark short + light long).
    canvas.save();
    canvas.clipPath(_superPath(cx, cy, a * 1.02));
    final density = w < 260 ? 7000 : 11000;
    _strands(
      canvas: canvas,
      rnd: rnd,
      cx: cx,
      cy: cy,
      a: a,
      base: base,
      count: (density * 0.42).round(),
      tone: 0.30,
      alphaMax: 0.34,
      lenBase: 0.045,
      lenVar: 0.095,
      widthBase: 0.8,
      towardBlack: true,
    );
    _strands(
      canvas: canvas,
      rnd: rnd,
      cx: cx,
      cy: cy,
      a: a,
      base: base,
      count: (density * 0.58).round(),
      tone: 0.28,
      alphaMax: 0.30,
      lenBase: 0.055,
      lenVar: 0.12,
      widthBase: 0.7,
      towardBlack: false,
    );
    canvas.restore();

    // (5) Tip sheen.
    canvas.save();
    canvas.clipPath(_superPath(cx, cy, a * 0.99));
    final sheen = Paint()
      ..shader = ui.Gradient.radial(
        Offset(cx - a * 0.22, cy - a * 0.30),
        a * 0.75,
        [
          const Color(0x2EFFFFFF),
          const Color(0x00FFFFFF),
        ],
      );
    canvas.drawRect(Offset.zero & size, sheen);

    // (6) Lower-right occlusion.
    final oc = Paint()
      ..shader = ui.Gradient.linear(
        Offset(cx + a * 0.2, cy + a * 0.2),
        Offset(cx + a * 0.9, cy + a * 0.95),
        const [
          Color(0x00000000),
          Color(0x38000000),
        ],
      );
    canvas.drawRect(Offset.zero & size, oc);
    canvas.restore();
  }

  static double shapeRadius(double theta) {
    final c = math.cos(theta).abs();
    final s = math.sin(theta).abs();
    return 1 /
        math.pow(
          math.pow(c, exp) + math.pow(s, exp),
          1 / exp,
        );
  }

  /// Silhouette used for shadows / hit testing (same geometry as the fur body).
  static Path silhouette(Size size) {
    final a = math.min(size.width, size.height) * 0.42;
    return _superPath(size.width / 2, size.height / 2, a * 1.02);
  }

  static Path _superPath(double cx, double cy, double a, {int steps = 220}) {
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final t = (i / steps) * math.pi * 2;
      final r = shapeRadius(t) * a;
      final x = cx + math.cos(t) * r;
      final y = cy + math.sin(t) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  static void _strands({
    required Canvas canvas,
    required double Function() rnd,
    required double cx,
    required double cy,
    required double a,
    required Color base,
    required int count,
    required double tone,
    required double alphaMax,
    required double lenBase,
    required double lenVar,
    required double widthBase,
    required bool towardBlack,
  }) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final mixTarget =
        towardBlack ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

    for (var i = 0; i < count; i++) {
      final t = rnd() * math.pi * 2;
      final R = shapeRadius(t);
      final u = math.sqrt(rnd());
      final bx = cx + math.cos(t) * R * a * u;
      final by = cy + math.sin(t) * R * a * u;

      final len = a * (lenBase + lenVar * math.pow(u, 2.2));
      final wob = (rnd() - 0.5) * 0.34;
      final tx = bx + math.cos(t + wob) * len;
      final ty = by + math.sin(t + wob) * len;
      final bend = (rnd() - 0.5) * a * 0.02;

      final mixAmt = tone * (0.5 + rnd());
      final col = Color.lerp(base, mixTarget, mixAmt)!
          .withValues(alpha: alphaMax * (0.45 + rnd() * 0.55));
      paint
        ..color = col
        ..strokeWidth = widthBase * (0.6 + rnd() * 0.9);

      final path = Path()
        ..moveTo(bx, by)
        ..quadraticBezierTo(
          (bx + tx) / 2 - math.sin(t) * bend,
          (by + ty) / 2 + math.cos(t) * bend,
          tx,
          ty,
        );
      canvas.drawPath(path, paint);
    }
  }
}
