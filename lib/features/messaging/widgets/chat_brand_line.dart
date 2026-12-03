import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';

/// Full-width brand line with a coral marker on its left end (C-WA).
///
/// The marker is laid out inside the widget (no negative offsets), so
/// siblings painted after it can never cover it.
class ChatBrandLine extends StatelessWidget {
  final double lineHeight;
  final double markerWidth;
  final double markerHeight;

  const ChatBrandLine({
    super.key,
    required this.lineHeight,
    required this.markerWidth,
    required this.markerHeight,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: markerHeight,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: (markerHeight - lineHeight) / 2,
            child: SizedBox(
              height: lineHeight,
              child: const ColoredBox(color: BrandTokens.lineColor),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: SizedBox(
              width: markerWidth,
              height: markerHeight,
              child: const ColoredBox(color: BrandTokens.accent),
            ),
          ),
        ],
      ),
    );
  }
}
