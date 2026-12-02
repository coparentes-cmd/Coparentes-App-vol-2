import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';

/// Square track 44×26, 1.5 px olive border, square knob; on = olive fill.
class SettingsSquareSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const SettingsSquareSwitch({
    super.key,
    required this.value,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled ? () => onChanged!(!value) : null,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 44,
              height: 26,
              decoration: BoxDecoration(
                color: value ? BrandTokens.olive : BrandTokens.paper,
                border: Border.all(
                  color: BrandTokens.olive,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.zero,
              ),
              child: Align(
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    width: 20,
                    height: 20,
                    color: value ? BrandTokens.creamLight : BrandTokens.olive,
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
