import 'package:flutter/material.dart';

import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';

/// Wizualna wysokość paska akcji kalendarza (switcher + „Zmiana grafiku”).
const double kBrandSegmentHeight = 36;

/// Pole kliknięcia nie mniejsze niż 44 px; wygląd paska zostaje [kBrandSegmentHeight].
const double kBrandSegmentTapHeight = BrandTokens.tap;

BoxDecoration brandSegmentChrome({required Color fill}) {
  return BoxDecoration(
    color: fill,
    borderRadius: BorderRadius.circular(999),
    border: Border.all(
      color: BrandTokens.brand,
      width: BrandTokens.lineWidth,
    ),
    boxShadow: const [
      BoxShadow(
        color: BrandTokens.buttonShadow,
        offset: Offset(0, 2),
        blurRadius: 0,
      ),
    ],
  );
}

TextStyle get _segmentLabelStyle => BrandText.s.copyWith(
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      height: 1.0,
    );

/// Segmented control — stała wysokość [kBrandSegmentHeight].
class BrandSegmentedControl extends StatelessWidget {
  static const double height = kBrandSegmentHeight;
  static const double _inset = 2;

  final int selectedIndex;
  final List<String> labels;
  final ValueChanged<int> onChanged;
  final double? width;

  const BrandSegmentedControl({
    super.key,
    required this.selectedIndex,
    required this.labels,
    required this.onChanged,
    this.width,
  }) : assert(labels.length >= 2);

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final count = labels.length;
    final clamped = selectedIndex.clamp(0, count - 1);

    return SizedBox(
      width: width,
      height: kBrandSegmentTapHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: width,
            height: height,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: brandSegmentChrome(fill: BrandTokens.card),
                child: Padding(
                  padding: const EdgeInsets.all(_inset),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final thumbW = constraints.maxWidth / count;
                      final left = thumbW * clamped;
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedPositioned(
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            left: left,
                            top: 0,
                            bottom: 0,
                            width: thumbW,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: BrandTokens.brand,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Row(
              children: [
                for (var i = 0; i < count; i++)
                  Expanded(
                    child: _SegmentLabel(
                      label: labels[i],
                      selected: i == clamped,
                      reduceMotion: reduceMotion,
                      onTap: () => onChanged(i),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill action — ta sama wysokość i chrome co [BrandSegmentedControl].
class BrandPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Widget? badge;

  const BrandPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    // Ten sam fill co track switchera (card) — bg zlewa się z tłem i wygląda na mniejszy.
    final chrome = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          height: kBrandSegmentTapHeight,
          child: Center(
            child: SizedBox(
              height: kBrandSegmentHeight,
              child: DecoratedBox(
                decoration: brandSegmentChrome(fill: BrandTokens.card),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    child: Text(
                      label,
                      style:
                          _segmentLabelStyle.copyWith(color: BrandTokens.brand),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final button = Semantics(
      button: true,
      label: label,
      child: chrome,
    );

    if (badge == null) return button;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        button,
        Positioned(
          top: -2,
          right: -2,
          child: badge!,
        ),
      ],
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  final String label;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  const _SegmentLabel({
    required this.label,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              style: _segmentLabelStyle.copyWith(
                color: selected ? BrandTokens.onBrand : BrandTokens.brand,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
