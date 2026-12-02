import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

/// Settings checkbox row (≥ 44 px) for Raporty chapter toggles.
class SettingsCheckboxRow extends StatelessWidget {
  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool showDivider;

  const SettingsCheckboxRow({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    this.onChanged,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: BrandTokens.paper,
          child: InkWell(
            onTap: onChanged == null ? null : () => onChanged!(!value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BrandTokens.gutter,
                  vertical: BrandTokens.space8,
                ),
                child: Row(
                  children: [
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
                          if (hint != null) ...[
                            const SizedBox(height: BrandTokens.space4),
                            Text(
                              hint!,
                              style: BrandText.s.copyWith(
                                color: BrandTokens.muted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Checkbox(
                      value: value,
                      onChanged: onChanged == null
                          ? null
                          : (v) => onChanged!(v ?? false),
                      fillColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return BrandTokens.action;
                        }
                        return BrandTokens.paper;
                      }),
                      side: const BorderSide(
                        color: BrandTokens.olive,
                        width: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            color: BrandTokens.rowHair,
          ),
      ],
    );
  }
}
