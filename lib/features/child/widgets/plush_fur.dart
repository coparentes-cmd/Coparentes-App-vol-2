import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Plush ("puchata") fur texture for the child panel (book §9, v3.0 + plush).
///
/// Layers, bottom → top: soft halo, undercoat, volume light, short dense
/// strands (calmer under the labels), sheen, bottom occlusion, soft feather
/// ring, short edge fuzz. Everything is seeded, so a given colour + size
/// always produces the same texture. Strokes are bucketed into a few paths
/// (one per colour/alpha/width bucket) and the result is cached as a
/// [ui.Picture], so the hub scrolls without re-generating fur.

/// Deterministic LCG (same constants as the web reference renderer).
class PlushRandom {
  PlushRandom(int seed) : _s = (seed & 0xFFFFFFFF) == 0 ? 1 : seed & 0xFFFFFFFF;

  int _s;

  double next() {
    _s = (_s * 1664525 + 1013904223) & 0xFFFFFFFF;
    return _s / 4294967296.0;
  }
}

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t.clamp(0.0, 1.0))!;

double _luminance(Color c) => c.computeLuminance();

/// Groups strokes by quantised colour/alpha/width so a texture with tens of
/// thousands of hairs is drawn with a few dozen [Canvas.drawPath] calls.
class _StrokeBuckets {
  final Map<int, Path> _paths = <int, Path>{};
  final Map<int, Paint> _paints = <int, Paint>{};

  void add({
    required Color base,
    required bool towardsBlack,
    required double amount,
    required double alpha,
    required double width,
    required Offset from,
    required Offset control,
    required Offset to,
  }) {
    final aQ = (amount.clamp(0.0, 1.0) * 7).round();
    final alQ = (alpha.clamp(0.0, 1.0) * 7).round();
    final wQ = (width * 2).round().clamp(1, 4);
    final key = (towardsBlack ? 1 : 0) | (aQ << 1) | (alQ << 5) | (wQ << 9);
    final path = _paths.putIfAbsent(key, () {
      final target = towardsBlack ? Colors.black : Colors.white;
      _paints[key] = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = wQ / 2
        ..color = _mix(base, target, aQ / 7).withValues(alpha: alQ / 7);
      return Path();
    });
    path
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
  }

  void flush(Canvas canvas) {
    for (final entry in _paths.entries) {
      canvas.drawPath(entry.value, _paints[entry.key]!);
    }
  }
}

/// Paints plush fur clipped/shaped by [shape] into [canvas].
///
/// Hairs near the centre (where labels sit) are shorter and fainter so the
/// text stays readable.
void paintPlushShape(
  Canvas canvas,
  Size size,
  Path shape, {
  required Color base,
  required Color lightTint,
  required int seed,
}) {
  final w = size.width;
  final h = size.height;
  final a = math.min(w, h) / 2;
  final cx = w * 0.51;
  final cy = h * 0.51;
  final light = _luminance(base) > 0.45;
  final rnd = PlushRandom(seed);

  // 1. Halo — the silhouette is not "cut with a knife".
  canvas.save();
  canvas.translate(cx, cy);
  canvas.scale(1.025, 1.035);
  canvas.translate(-cx, -cy);
  canvas.drawPath(
    shape,
    Paint()
      ..color = _mix(base, Colors.white, 0.15).withValues(alpha: 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, a * 0.045),
  );
  canvas.restore();

  // 2. Undercoat.
  canvas.drawPath(
    shape,
    Paint()..color = _mix(base, Colors.black, light ? 0.22 : 0.38),
  );

  // 3. Volume — light from the top-left, darker bottom-right.
  final bounds = Offset.zero & size;
  canvas.save();
  canvas.clipPath(shape);
  canvas.drawRect(
    bounds.inflate(20),
    Paint()
      ..shader = ui.Gradient.radial(
        Offset(cx - w * 0.18, cy - h * 0.26),
        math.max(w, h) * 0.62,
        <Color>[
          _mix(lightTint, Colors.white, light ? 0.40 : 0.34),
          _mix(base, Colors.white, 0.08),
          _mix(base, Colors.black, 0.16),
          _mix(base, Colors.black, 0.42),
        ],
        const <double>[0.0, 0.38, 0.72, 1.0],
      ),
  );
  canvas.restore();

  // 4. Short, dense hair (not clipped, so hairs near the rim spill over it).
  final hair = _StrokeBuckets();
  final count = (w * h * 0.40).round();
  void strands(double tone, double alphaMax, double len0, double lenVar,
      double width) {
    for (var i = 0; i < count ~/ 2; i++) {
      var x = 0.0, y = 0.0;
      var tries = 0;
      do {
        x = rnd.next() * w;
        y = rnd.next() * h;
        tries++;
      } while (!shape.contains(Offset(x, y)) && tries < 30);
      final dx = (x - cx) / (w * 0.47);
      final dy = (y - cy) / (h * 0.47);
      final u = math.min(1.0, math.sqrt(dx * dx + dy * dy));
      final calm = 0.55 + 0.45 * math.pow(u, 2.2);
      var t = math.atan2(y - cy, x - cx);
      t = math.atan2(math.sin(t) + 0.35, math.cos(t)) + (rnd.next() - 0.5) * 1.1;
      final len = a * (len0 + lenVar * u * u) * (0.6 + 0.4 * calm);
      final tx = x + math.cos(t) * len;
      final ty = y + math.sin(t) * len;
      final bend = (rnd.next() - 0.5) * a * 0.03;
      hair.add(
        base: base,
        towardsBlack: tone > 0,
        amount: tone.abs() * (0.5 + rnd.next()),
        alpha: alphaMax * calm * (0.45 + rnd.next() * 0.55),
        width: width * (0.6 + rnd.next() * 0.9),
        from: Offset(x, y),
        control: Offset(
          (x + tx) / 2 - math.sin(t) * bend,
          (y + ty) / 2 + math.cos(t) * bend,
        ),
        to: Offset(tx, ty),
      );
    }
  }

  strands(0.30, 0.36, 0.035, 0.05, 0.75);
  strands(-(light ? 0.38 : 0.32), 0.34, 0.04, 0.06, 0.65);
  hair.flush(canvas);

  canvas.save();
  canvas.clipPath(shape);
  // 5. Sheen.
  final sheenCenter = Offset(cx - w * 0.16, cy - h * 0.28);
  canvas.drawRect(
    bounds,
    Paint()
      ..shader = ui.Gradient.radial(
        sheenCenter,
        a * 0.95,
        const <Color>[Color(0x29FFFFFF), Color(0x00FFFFFF)],
      ),
  );
  // 6. Bottom occlusion.
  canvas.drawRect(
    bounds,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, h * 0.55),
        Offset(0, h),
        const <Color>[Color(0x00000000), Color(0x33000000)],
      ),
  );
  canvas.restore();

  // 7. Soft feather ring.
  canvas.drawPath(
    shape,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = a * 0.07
      ..color = _mix(base, Colors.black, 0.08).withValues(alpha: 0.55)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, a * 0.035),
  );

  // 8. Short edge fuzz along the outline.
  final fuzz = _StrokeBuckets();
  final metrics = shape.computeMetrics().toList();
  for (var round = 0; round < 10; round++) {
    for (final metric in metrics) {
      final steps = (metric.length / 1.2).round();
      for (var i = 0; i < steps; i++) {
        final tan = metric.getTangentForOffset(metric.length * i / steps);
        if (tan == null) continue;
        final q = tan.position;
        var nx = tan.vector.dy;
        var ny = -tan.vector.dx;
        if ((q.dx - cx) * nx + (q.dy - cy) * ny < 0) {
          nx = -nx;
          ny = -ny;
        }
        final inset = rnd.next() * a * 0.05;
        final x = q.dx - nx * inset;
        final y = q.dy - ny * inset;
        final t = math.atan2(ny + 0.25, nx) + (rnd.next() - 0.5) * 1.6;
        final len = a * (0.035 + rnd.next() * 0.06);
        final bottom = (q.dy - cy) / (h * 0.5);
        final shade =
            bottom > 0 ? 0.10 + 0.25 * bottom : -(0.12 + 0.15 * -bottom);
        final bend = (rnd.next() - 0.5) * a * 0.04;
        fuzz.add(
          base: base,
          towardsBlack: shade > 0,
          amount: shade.abs() * (0.6 + rnd.next() * 0.8),
          alpha: 0.22 + rnd.next() * 0.38,
          width: 0.5 + rnd.next() * 0.7,
          from: Offset(x, y),
          control: Offset(
            x + math.cos(t) * len / 2 - math.sin(t) * bend,
            y + math.sin(t) * len / 2 + math.cos(t) * bend,
          ),
          to: Offset(x + math.cos(t) * len, y + math.sin(t) * len),
        );
      }
    }
  }
  fuzz.flush(canvas);
}

/// Plush carpet filling a whole rectangle (child hub background).
void paintPlushCarpet(Canvas canvas, Size size, Color base, {int seed = 99}) {
  final w = size.width;
  final h = size.height;
  final rect = Offset.zero & size;
  canvas.drawRect(rect, Paint()..color = _mix(base, Colors.black, 0.30));
  canvas.drawRect(
    rect,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset(w * 0.28, h * 0.21),
        math.max(w, h) * 0.75,
        <Color>[
          _mix(base, Colors.white, 0.10),
          base,
          _mix(base, Colors.black, 0.35),
        ],
        const <double>[0.0, 0.5, 1.0],
      ),
  );
  final rnd = PlushRandom(seed);
  final hair = _StrokeBuckets();
  final count = math.min(150000, (w * h * 0.36).round());
  for (var i = 0; i < count; i++) {
    final x = rnd.next() * (w + 10) - 5;
    final y = rnd.next() * (h + 16) - 8;
    final t = math.pi / 2 + (rnd.next() - 0.5) * 1.6;
    final len = 4 + rnd.next() * 6;
    final towardsBlack = rnd.next() < 0.5;
    final ex = x + math.cos(t) * len;
    final ey = y + math.sin(t) * len;
    hair.add(
      base: base,
      towardsBlack: towardsBlack,
      amount: 0.15 + rnd.next() * 0.3,
      alpha: 0.18 + rnd.next() * 0.3,
      width: 0.5 + rnd.next() * 0.7,
      from: Offset(x, y),
      control: Offset((x + ex) / 2, (y + ey) / 2),
      to: Offset(ex, ey),
    );
  }
  hair.flush(canvas);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, h),
        const <Color>[Color(0x2E000000), Color(0x00000000), Color(0x38000000)],
        const <double>[0.0, 0.3, 1.0],
      ),
  );
}

/// Caches recorded fur so each texture is generated once per colour/size.
class PlushPictureCache {
  PlushPictureCache._();

  static final Map<String, ui.Picture> _cache = <String, ui.Picture>{};

  static ui.Picture obtain(String key, Size size, void Function(Canvas) draw) {
    final fullKey = '$key@${size.width.toStringAsFixed(1)}x'
        '${size.height.toStringAsFixed(1)}';
    final cached = _cache[fullKey];
    if (cached != null) return cached;
    if (_cache.length > 24) {
      for (final p in _cache.values) {
        p.dispose();
      }
      _cache.clear();
    }
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    _cache[fullKey] = picture;
    return picture;
  }
}

/// Full-bleed plush background for the child hub.
class PlushBackground extends StatelessWidget {
  const PlushBackground({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _PlushCarpetPainter(color),
        size: Size.infinite,
      ),
    );
  }
}

class _PlushCarpetPainter extends CustomPainter {
  _PlushCarpetPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final picture = PlushPictureCache.obtain(
      'carpet-${color.toARGB32()}',
      size,
      (c) => paintPlushCarpet(c, size, color),
    );
    canvas.drawPicture(picture);
  }

  @override
  bool shouldRepaint(covariant _PlushCarpetPainter oldDelegate) =>
      oldDelegate.color != color;
}
