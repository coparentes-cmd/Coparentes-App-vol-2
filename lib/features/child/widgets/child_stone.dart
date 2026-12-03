import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import 'plush_render.dart';

/// Child-hub entry stone (guidelines §9 colours + Genspark plush §11–15).
///
/// Shape/texture follow the onboarding plush renderer (superellipse + radial
/// fur). Palette fills stay brand tokens from [ChildStonePalette].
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
    // Stable seed per label so the pile doesn't reshuffle every rebuild.
    final seed = label.hashCode == 0 ? 7 : label.hashCode.abs();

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
                shadowTint: shadowTint,
                seed: seed,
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
    fontSize: 34,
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

/// Public silhouette (tests / hit helpers). Same superellipse as plush body.
Path childStonePath(Size size) => PlushRender.silhouette(size);

class _StonePainter extends CustomPainter {
  _StonePainter({
    required this.fill,
    required this.shadowTint,
    required this.seed,
  });

  final Color fill;
  final Color shadowTint;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final path = PlushRender.silhouette(size);

    canvas.drawShadow(
      path.shift(const Offset(0, 10)),
      shadowTint.withValues(alpha: 0.55),
      14,
      false,
    );
    final contact = Paint()
      ..color = const Color(0x55000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4);
    canvas.drawPath(path.shift(const Offset(0, 2)), contact);

    // Cached plush picture (Genspark §11–15) — transform only, no re-strand.
    final picture = PlushRender.pictureFor(
      color: fill,
      size: size,
      seed: seed,
    );
    canvas.drawPicture(picture);
  }

  @override
  bool shouldRepaint(covariant _StonePainter oldDelegate) {
    return fill != oldDelegate.fill ||
        shadowTint != oldDelegate.shadowTint ||
        seed != oldDelegate.seed;
  }
}
