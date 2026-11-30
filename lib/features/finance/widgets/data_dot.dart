import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';
import '../finance_view_math.dart';

/// 8 px DATA colour marker (TD3 / TD6 / GO T5).
///
/// On light grounds: Jedzenie gets a 1 px brand ring; Inne is hollow with a
/// muted ring. Other fills are solid.
class DataDot extends StatelessWidget {
  final Color color;
  final double size;

  const DataDot({
    super.key,
    required this.color,
    this.size = 8,
  });

  @override
  Widget build(BuildContext context) {
    final hollow = isDataOtherDot(color);
    final foodRing = isDataFoodDot(color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: hollow ? Colors.transparent : color,
        shape: BoxShape.circle,
        border: hollow
            ? Border.all(color: BrandTokens.muted, width: 1.5)
            : foodRing
                ? Border.all(color: BrandTokens.brand, width: 1)
                : null,
      ),
    );
  }
}
