import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';

/// Rodzaj przycisku marki.
///
/// * [primary] — wypełniony kolorem marki, „wypukły” (światło u góry,
///   ciemniejsza dolna krawędź, delikatny cień kontaktowy).
/// * [secondary] — obrys marki na tle strony, ta sama głębia, lżejszy cień.
/// * [text] — sam tekst: tylko efekt wciśnięcia.
/// * [flat] — filtry / przełączniki: płaskie, tylko wciśnięcie o 1 px.
enum BrandButtonVariant { primary, secondary, text, flat }

/// Wyłącza „wypukły” wygląd przycisków w poddrzewie (panel dziecka).
class BrandButtonScope extends InheritedWidget {
  final bool flat;

  const BrandButtonScope({
    super.key,
    required this.flat,
    required super.child,
  });

  static bool isFlat(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrandButtonScope>()?.flat ??
      false;

  @override
  bool updateShouldNotify(BrandButtonScope oldWidget) => oldWidget.flat != flat;
}

/// Style przycisków: subtelna głębia + natychmiastowe wciśnięcie (1 px w dół,
/// cień do środka) + lekka wibracja. Kwadratowe rogi, bez animacji.
abstract final class BrandButtonStyles {
  static bool _raised(BrandButtonVariant v) =>
      v == BrandButtonVariant.primary || v == BrandButtonVariant.secondary;

  /// Nakłada głębię i wciśnięcie na istniejący [base] (np. styl z motywu).
  static ButtonStyle polish(ButtonStyle base, BrandButtonVariant variant) {
    final raised = _raised(variant);
    return base.copyWith(
      elevation: WidgetStateProperty.resolveWith((states) {
        if (!raised ||
            states.contains(WidgetState.disabled) ||
            states.contains(WidgetState.pressed)) {
          return 0;
        }
        return 1;
      }),
      shadowColor: WidgetStatePropertyAll(
        BrandTokens.ink.withValues(
          alpha: variant == BrandButtonVariant.primary ? 0.5 : 0.3,
        ),
      ),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      animationDuration: Duration.zero,
      splashFactory: NoSplash.splashFactory,
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) {
          return BrandTokens.ink.withValues(alpha: 0.04);
        }
        return Colors.transparent;
      }),
      backgroundBuilder: (context, states, child) => _BrandButtonLayer(
        variant: variant,
        states: states,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }

  /// Gotowy styl dla powierzchni przycisku o danym kolorze i obrysie.
  static ButtonStyle surface(
    BuildContext context, {
    required Color background,
    required Color foreground,
    BorderSide side = BorderSide.none,
    BrandButtonVariant variant = BrandButtonVariant.primary,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    Size minimumSize = Size.zero,
    TextStyle? textStyle,
  }) {
    final base = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? background.withValues(alpha: background.a * 0.4)
            : background,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? foreground.withValues(alpha: 0.4)
            : foreground,
      ),
      side: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) && side != BorderSide.none
                ? side.copyWith(color: side.color.withValues(alpha: 0.4))
                : side,
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      padding: WidgetStatePropertyAll(padding),
      minimumSize: WidgetStatePropertyAll(minimumSize),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      overlayColor: WidgetStatePropertyAll(
        BrandTokens.ink.withValues(alpha: 0.06),
      ),
      textStyle: textStyle == null ? null : WidgetStatePropertyAll(textStyle),
    );
    if (BrandButtonScope.isFlat(context)) return base;
    return polish(base, variant);
  }
}

/// Warstwa przycisku: światło u góry, ciemniejsza dolna krawędź, a po
/// naciśnięciu — treść 1 px niżej i cień od góry do środka. Wibracja przy
/// naciśnięciu. Pierścień fokusu 2 px dla klawiatury.
class _BrandButtonLayer extends StatefulWidget {
  final BrandButtonVariant variant;
  final Set<WidgetState> states;
  final Widget child;

  const _BrandButtonLayer({
    required this.variant,
    required this.states,
    required this.child,
  });

  @override
  State<_BrandButtonLayer> createState() => _BrandButtonLayerState();
}

class _BrandButtonLayerState extends State<_BrandButtonLayer> {
  @override
  void didUpdateWidget(covariant _BrandButtonLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasPressed = oldWidget.states.contains(WidgetState.pressed);
    final isPressed = widget.states.contains(WidgetState.pressed);
    if (isPressed && !wasPressed) {
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final states = widget.states;
    final variant = widget.variant;
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed) && !disabled;
    final focused = states.contains(WidgetState.focused) && !disabled;
    final raised = BrandButtonStyles._raised(variant);

    return Stack(
      // Treść dostaje pełny rozmiar przycisku → etykieta zostaje wyśrodkowana.
      fit: StackFit.passthrough,
      children: [
        Transform.translate(
          offset: Offset(0, pressed ? 1 : 0),
          child: widget.child,
        ),
        if (raised && !disabled && !pressed) ...[
          // Światło na górnej krawędzi (1 px).
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 1,
            child: IgnorePointer(
              child: ColoredBox(
                color: BrandTokens.onBrand.withValues(
                  alpha: variant == BrandButtonVariant.primary ? 0.35 : 0.6,
                ),
              ),
            ),
          ),
          // Ciemniejsza dolna krawędź (2 px).
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 2,
            child: IgnorePointer(
              child: ColoredBox(
                color: BrandTokens.ink.withValues(
                  alpha: variant == BrandButtonVariant.primary ? 0.19 : 0.15,
                ),
              ),
            ),
          ),
        ],
        if (raised && pressed)
          // Cień „do środka” od góry — przycisk wygląda na wciśnięty.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 4,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      BrandTokens.ink.withValues(alpha: 0.25),
                      BrandTokens.ink.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (focused)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: variant == BrandButtonVariant.primary
                        ? BrandTokens.onBrand
                        : BrandTokens.brand,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Kwadratowy przycisk marki z etykietą (np. „+ Dodaj”).
class BrandButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final BrandButtonVariant variant;
  final bool leadingPlus;
  final double horizontalPadding;

  const BrandButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrandButtonVariant.primary,
    this.leadingPlus = false,
    this.horizontalPadding = 12,
  });

  @override
  Widget build(BuildContext context) {
    final filled = variant == BrandButtonVariant.primary;
    final fg = filled ? BrandTokens.onBrand : BrandTokens.brand;
    final textStyle = BrandText.s.copyWith(
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      height: 1.0,
    );
    return TextButton(
      onPressed: onPressed,
      style: BrandButtonStyles.surface(
        context,
        background: filled
            ? BrandTokens.brand
            : (variant == BrandButtonVariant.text
                ? Colors.transparent
                : BrandTokens.bg),
        foreground: fg,
        side: variant == BrandButtonVariant.text
            ? BorderSide.none
            : const BorderSide(
                color: BrandTokens.brand,
                width: BrandTokens.lineWidth,
              ),
        variant: variant,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
        textStyle: textStyle,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingPlus) ...[
            const ExcludeSemantics(child: Text('+')),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}

/// Zamiennik `Material(color, shape) + InkWell(onTap)` dla własnych
/// przycisków (filtry, przełączniki, akcje): ta sama treść, wspólne
/// zachowanie przy naciśnięciu.
class BrandTapSurface extends StatelessWidget {
  final Color color;
  final BorderSide side;
  final VoidCallback? onTap;
  final BrandButtonVariant variant;
  final Widget child;

  const BrandTapSurface({
    super.key,
    required this.color,
    required this.onTap,
    required this.child,
    this.side = BorderSide.none,
    this.variant = BrandButtonVariant.flat,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: BrandButtonStyles.surface(
        context,
        background: color,
        foreground: BrandTokens.ink,
        side: side,
        variant: variant,
      ),
      child: child,
    );
  }
}
