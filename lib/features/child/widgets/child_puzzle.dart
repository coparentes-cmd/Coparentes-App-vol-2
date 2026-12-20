import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';

/// Flat edge, outward tab (male), or inward blank (female socket).
enum PuzzleEdge { flat, tab, blank }

/// Puzzle-piece entry button for the child hub (1:1 square body + knobs).
class ChildPuzzle extends StatelessWidget {
  const ChildPuzzle({
    super.key,
    required this.label,
    required this.hint,
    required this.fill,
    required this.gradientTop,
    required this.shadowTint,
    required this.textColor,
    required this.semanticsLabel,
    required this.onTap,
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
    this.size = 180,
    this.labelDx = 0,
    this.labelMaxLines = 2,
  });

  final String label;
  final String hint;
  final Color fill;
  final Color gradientTop;
  final Color shadowTint;
  final Color textColor;
  final String semanticsLabel;
  final VoidCallback onTap;
  final PuzzleEdge top;
  final PuzzleEdge right;
  final PuzzleEdge bottom;
  final PuzzleEdge left;
  /// Outer 1:1 box (body + knobs).
  final double size;

  /// Horizontal shift of the label only. Positive moves the word right.
  final double labelDx;

  /// Puzzle labels stay on one line when [labelMaxLines] is 1.
  final int labelMaxLines;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _PuzzlePainter(
              fill: fill,
              gradientTop: gradientTop,
              shadowTint: shadowTint,
              top: top,
              right: right,
              bottom: bottom,
              left: left,
            ),
            child: Padding(
              padding: EdgeInsets.all(size * 0.22),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: size * 0.56),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.translate(
                        offset: Offset(labelDx, 0),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: _labelStyle(textColor),
                          maxLines: labelMaxLines,
                          softWrap: labelMaxLines > 1,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                      if (hint.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          hint,
                          textAlign: TextAlign.center,
                          style: _hintStyle(textColor),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _labelStyle(Color color) {
  return TextStyle(
    fontFamily: BrandText.sans,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: color,
    height: 1.05,
    fontVariations: const <FontVariation>[
      FontVariation('wght', 700),
    ],
  );
}

TextStyle _hintStyle(Color color) {
  return TextStyle(
    fontFamily: BrandText.sans,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: color.withValues(alpha: 0.92),
    height: 1.15,
    fontVariations: const <FontVariation>[
      FontVariation('wght', 600),
    ],
  );
}

/// Classic jigsaw: square body, sharp corners, semicircle knobs (ref 1:1 art).
Path childPuzzlePath(
  Size size, {
  required PuzzleEdge top,
  required PuzzleEdge right,
  required PuzzleEdge bottom,
  required PuzzleEdge left,
}) {
  final w = size.width;
  final h = size.height;
  final k = math.min(w, h) * 0.145;
  final l = k;
  final t = k;
  final r = w - k;
  final b = h - k;
  final path = Path();

  void horizontal({
    required double y,
    required double fromX,
    required double toX,
    required PuzzleEdge kind,
    required bool leftToRight,
  }) {
    final midX = (fromX + toX) / 2;
    if (kind == PuzzleEdge.flat) {
      path.lineTo(toX, y);
      return;
    }
    // Tab = out of body; blank = into body. Direction flips with travel.
    final tabOutClockwise = leftToRight ? false : true;
    final clockwise = kind == PuzzleEdge.tab ? tabOutClockwise : !tabOutClockwise;
    final first = leftToRight ? midX - k : midX + k;
    final second = leftToRight ? midX + k : midX - k;
    path.lineTo(first, y);
    path.arcToPoint(
      Offset(second, y),
      radius: Radius.circular(k),
      clockwise: clockwise,
    );
    path.lineTo(toX, y);
  }

  void vertical({
    required double x,
    required double fromY,
    required double toY,
    required PuzzleEdge kind,
    required bool topToBottom,
  }) {
    final midY = (fromY + toY) / 2;
    if (kind == PuzzleEdge.flat) {
      path.lineTo(x, toY);
      return;
    }
    final tabOutClockwise = topToBottom ? false : true;
    final clockwise = kind == PuzzleEdge.tab ? tabOutClockwise : !tabOutClockwise;
    final first = topToBottom ? midY - k : midY + k;
    final second = topToBottom ? midY + k : midY - k;
    path.lineTo(x, first);
    path.arcToPoint(
      Offset(x, second),
      radius: Radius.circular(k),
      clockwise: clockwise,
    );
    path.lineTo(x, toY);
  }

  path.moveTo(l, t);
  horizontal(y: t, fromX: l, toX: r, kind: top, leftToRight: true);
  vertical(x: r, fromY: t, toY: b, kind: right, topToBottom: true);
  horizontal(y: b, fromX: r, toX: l, kind: bottom, leftToRight: false);
  vertical(x: l, fromY: b, toY: t, kind: left, topToBottom: false);
  path.close();
  return path;
}

class _PuzzlePainter extends CustomPainter {
  _PuzzlePainter({
    required this.fill,
    required this.gradientTop,
    required this.shadowTint,
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  });

  final Color fill;
  final Color gradientTop;
  final Color shadowTint;
  final PuzzleEdge top;
  final PuzzleEdge right;
  final PuzzleEdge bottom;
  final PuzzleEdge left;

  @override
  void paint(Canvas canvas, Size size) {
    final path = childPuzzlePath(
      size,
      top: top,
      right: right,
      bottom: bottom,
      left: left,
    );
    final rect = Offset.zero & size;
    const depth = Offset(3.5, 7);

    // Soft ground shadow.
    canvas.drawShadow(
      path.shift(const Offset(1, 10)),
      shadowTint.withValues(alpha: 0.55),
      14,
      false,
    );

    // Extruded “side” — darker body shifted down-right.
    final sideColor = Color.lerp(fill, const Color(0xFF000000), 0.38)!;
    canvas.drawPath(
      path.shift(depth),
      Paint()..color = sideColor.withValues(alpha: 0.92),
    );

    // Main face — lit from top-left.
    final face = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(gradientTop, Colors.white, 0.28)!,
          gradientTop,
          fill,
          Color.lerp(fill, const Color(0xFF000000), 0.14)!,
        ],
        stops: const [0.0, 0.28, 0.62, 1.0],
      ).createShader(rect);
    canvas.drawPath(path, face);

    canvas.save();
    canvas.clipPath(path);

    // Bevel highlight (top / left).
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.center,
          colors: [
            Colors.white.withValues(alpha: 0.42),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );

    // Bottom-right occlusion.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.center,
          end: Alignment.bottomRight,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.18),
          ],
        ).createShader(rect),
    );

    // Specular gloss strip (subtle).
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.12, size.width, size.height * 0.22),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );

    canvas.restore();

    // Light rim for plastic edge.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _PuzzlePainter oldDelegate) {
    return fill != oldDelegate.fill ||
        gradientTop != oldDelegate.gradientTop ||
        shadowTint != oldDelegate.shadowTint ||
        top != oldDelegate.top ||
        right != oldDelegate.right ||
        bottom != oldDelegate.bottom ||
        left != oldDelegate.left;
  }
}
