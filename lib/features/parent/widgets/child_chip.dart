import 'package:flutter/material.dart';

import '../../../../models/models.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';

class ChildChip extends StatelessWidget {
  final ChildProfile child;

  const ChildChip({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: BrandTokens.space12),
      padding: const EdgeInsets.all(BrandTokens.space12),
      decoration: const BoxDecoration(
        color: BrandTokens.paper,
        border: Border.fromBorderSide(BrandTokens.hairline),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            color: BrandTokens.solaceSoft,
            child: const Icon(
              Icons.child_care,
              color: BrandTokens.solace,
              size: 20,
            ),
          ),
          const SizedBox(height: BrandTokens.space8),
          Text(
            child.name.split(' ').first,
            style: BrandText.bodyStrong.copyWith(color: BrandTokens.olive),
          ),
          Text(
            '${child.age} lat · ${child.school?.split(' ').take(2).join(' ') ?? ''}',
            style: BrandText.small.copyWith(color: BrandTokens.muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
