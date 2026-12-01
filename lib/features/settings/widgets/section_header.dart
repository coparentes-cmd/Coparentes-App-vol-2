import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BrandTokens.gutter,
        BrandTokens.space24,
        BrandTokens.gutter,
        BrandTokens.space8,
      ),
      child: Text(
        title,
        style: BrandText.eyebrow.copyWith(color: BrandTokens.muted),
      ),
    );
  }
}