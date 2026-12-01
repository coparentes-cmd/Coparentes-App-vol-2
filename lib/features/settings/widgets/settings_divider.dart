import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';

class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: BrandTokens.gutter,
      endIndent: BrandTokens.gutter,
      color: BrandTokens.rowHair,
    );
  }
}
