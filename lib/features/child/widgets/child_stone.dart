import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';

/// Irregular pebble entry point for the child hub (guidelines §9).
class ChildStone extends StatelessWidget {
  const ChildStone({
    super.key,
    required this.label,
    required this.hint,
    required this.fill,
    required this.gradientTop,
    required this.shadowTint,
    required this.textColor,
    required this.rotationDegrees,
    required this.semanticsLabel,
    required this.onTap,
    this.width = 300,
  });

  final String label;
  final String hint;
  final Color fill;
  final Color gradientTop;
  final Color shadowTint;
  final Color textColor;
  final double rotationDegrees;
  final String semanticsLabel;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 0.72;
    final radians = rotationDegrees * math.pi / 180;

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Transform.rotate(
          angle: radians,
          child: SizedBox(
            width: width,
            height: height,
            child: CustomPaint(
              painter: _StonePainter(
                fill: fill,
                gradientTop: gradientTop,
                shadowTint: shadowTint,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.14,
                  vertical: height * 0.16,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: width * 0.72),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.rotate(
                          angle: (-rotationDegrees * 0.35) * math.pi / 180,
                          child: Text(
                            label,
                            style: _stoneLabelStyle(textColor),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hint.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Transform.rotate(
                            angle: (-rotationDegrees * 0.2) * math.pi / 180,
                            child: Text(
                              hint,
                              style: _stoneHintStyle(textColor),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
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
      ),
    );
  }
}

TextStyle _stoneLabelStyle(Color color) {
  return TextStyle(
    fontFamily: BrandText.sans,
    fontSize: 35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: color,
    height: 1.05,
    fontVariations: const <FontVariation>[
      FontVariation('wght', 700),
    ],
  );
}

TextStyle _stoneHintStyle(Color color) {
  return TextStyle(
    fontFamily: BrandText.sans,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: color.withValues(alpha: 0.92),
    height: 1.15,
    fontVariations: const <FontVariation>[
      FontVariation('wght', 600),
    ],
  );
}

Path childStonePath(Size size) {
  final w = size.width;
  final h = size.height;
  final path = Path();
  path.moveTo(w * 0.52, h * 0.06);
  path.cubicTo(w * 0.88, h * 0.00, w * 1.02, h * 0.32, w * 0.96, h * 0.55);
  path.cubicTo(w * 0.90, h * 0.88, w * 0.62, h * 1.02, w * 0.38, h * 0.96);
  path.cubicTo(w * 0.10, h * 0.90, w * -0.02, h * 0.58, w * 0.06, h * 0.34);
  path.cubicTo(w * 0.12, h * 0.12, w * 0.28, h * 0.08, w * 0.52, h * 0.06);
  path.close();
  return path;
}

class _StonePainter extends CustomPainter {
  _StonePainter({
    required this.fill,
    required this.gradientTop,
    required this.shadowTint,
  });

  final Color fill;
  final Color gradientTop;
  final Color shadowTint;

  @override
  void paint(Canvas canvas, Size size) {
    final path = childStonePath(size);

    canvas.drawShadow(
      path.shift(const Offset(0, 10)),
      shadowTint.withValues(alpha: 0.65),
      11,
      false,
    );

    final contact = Paint()
      ..color = const Color(0x66000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
    canvas.drawPath(path.shift(const Offset(0, 1.5)), contact);

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [gradientTop, fill],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, fillPaint);

    canvas.save();
    canvas.clipPath(path);
    final highlight = Paint()
      ..color = const Color(0x73FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawPath(path.shift(const Offset(0, 2.5)), highlight);

    final shade = Paint()
      ..color = const Color(0x38000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawPath(path.shift(const Offset(0, -4)), shade);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StonePainter oldDelegate) {
    return fill != oldDelegate.fill ||
        gradientTop != oldDelegate.gradientTop ||
        shadowTint != oldDelegate.shadowTint;
  }
}
