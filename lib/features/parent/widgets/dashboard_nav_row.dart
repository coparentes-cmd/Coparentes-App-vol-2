import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../widgets/animated_forward_arrow.dart';
import '../../../widgets/brand_button.dart';

/// Start menu row (book §8.3): title + meta + arrow — no numbers 01–04.
///
/// Matte terracotta 3D so the row reads as a tappable button at a glance.
class DashboardNavRow extends StatefulWidget {
  /// Kept for call-site compatibility; not shown (Teal v7 / T3).
  final String number;
  final String title;
  final String meta;
  final Color accent;
  final bool metaEmphasized;
  final VoidCallback onTap;

  const DashboardNavRow({
    super.key,
    this.number = '',
    required this.title,
    required this.meta,
    this.accent = BrandTokens.brand,
    required this.onTap,
    this.metaEmphasized = false,
  });

  @override
  State<DashboardNavRow> createState() => _DashboardNavRowState();
}

class _DashboardNavRowState extends State<DashboardNavRow> {
  int _arrowPlay = 0;

  @override
  Widget build(BuildContext context) {
    final showMeta = widget.meta.trim().isNotEmpty;
    // Call-site compatibility — numbered accents retired (T3).
    final _ = (widget.number, widget.accent);
    return BrandListRowSurface(
      onTap: () {
        setState(() => _arrowPlay++);
        widget.onTap();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: BrandTokens.tap),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrandTokens.space12,
            vertical: BrandTokens.space12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: BrandText.hero.copyWith(
                        color: BrandTokens.ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w400,
                        fontVariations: const [
                          FontVariation('opsz', 24),
                          FontVariation('wght', 400),
                        ],
                        height: 1.15,
                        letterSpacing: -0.24,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (showMeta) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (widget.metaEmphasized) ...[
                            SizedBox(
                              width: 8,
                              height: 8,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: BrandTokens.accent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            const SizedBox(width: BrandTokens.space8),
                          ],
                          Expanded(
                            child: Text(
                              widget.meta,
                              style: BrandText.s.copyWith(
                                color: widget.metaEmphasized
                                    ? BrandTokens.ink
                                    : BrandTokens.muted,
                                fontWeight: widget.metaEmphasized
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                fontVariations: [
                                  FontVariation(
                                    'wght',
                                    widget.metaEmphasized ? 700 : 400,
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: BrandTokens.space8),
              AnimatedForwardArrow(
                color: BrandTokens.ink,
                playToken: _arrowPlay,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
