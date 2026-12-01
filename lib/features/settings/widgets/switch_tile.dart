import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import 'settings_square_switch.dart';

class SwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final bool value;
  final Color activeColor;
  final bool isDark;
  final ValueChanged<bool>? onChanged;

  const SwitchTile({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    required this.value,
    required this.activeColor,
    required this.isDark,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandTokens.paper,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BrandTokens.gutter,
          vertical: BrandTokens.space8,
        ),
        child: Row(
          children: [
            Icon(icon, color: BrandTokens.olive, size: 20),
            const SizedBox(width: BrandTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: BrandText.m.copyWith(
                      fontWeight: FontWeight.w600,
                      color: BrandTokens.ink,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: BrandTokens.space4),
                    Text(
                      subtitle!,
                      style: BrandText.s.copyWith(color: BrandTokens.muted),
                    ),
                  ],
                ],
              ),
            ),
            SettingsSquareSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
