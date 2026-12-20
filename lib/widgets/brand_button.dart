import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';

/// Rodzaj przycisku marki.
///
/// * [primary] — wypełniony, matowy 3D jak terakota (miękkie światło u góry,
///   zaciemnienie dołu, krótki cień — bez błyszczącego „plastiku”).
/// * [secondary] — obrys na tle strony, ta sama matowa głębia, lżejszy cień.
/// * [text] — sam tekst: tylko efekt wciśnięcia.
/// * [flat] — filtry / przełączniki: płaskie, tylko wciśnięcie o 1 px.
enum BrandButtonVariant { primary, secondary, text, flat }

/// Wyłącza „wypukły” wygląd przycisków w poddrzewie (panel dziecka).
/// [radius] — np. `0` dla dużych wierszy Start / list (nie zaokrąglamy kart).
class BrandButtonScope extends InheritedWidget {
  final bool flat;
  final double radius;

  const BrandButtonScope({
    super.key,
    required this.flat,
    this.radius = BrandTokens.radiusButton,
    required super.child,
  });

  static bool isFlat(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrandButtonScope>()?.flat ??
      false;

  static double radiusOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrandButtonScope>()?.radius ??
      BrandTokens.radiusButton;

  @override
  bool updateShouldNotify(BrandButtonScope oldWidget) =>
      oldWidget.flat != flat || oldWidget.radius != radius;
}

/// Style przycisków: matowa głębia (terracotta) + natychmiastowe wciśnięcie
/// (1 px w dół) + lekka wibracja. Kwadratowe rogi, bez animacji błysku.
abstract final class BrandButtonStyles {
  static bool _raised(BrandButtonVariant v) =>
      v == BrandButtonVariant.primary || v == BrandButtonVariant.secondary;

  /// Nakłada matową głębię i wciśnięcie na istniejący [base] (np. styl z motywu).
  static ButtonStyle polish(ButtonStyle base, BrandButtonVariant variant) {
    final raised = _raised(variant);
    final primary = variant == BrandButtonVariant.primary;
    return base.copyWith(
      elevation: WidgetStateProperty.resolveWith((states) {
        if (!raised ||
            states.contains(WidgetState.disabled) ||
            states.contains(WidgetState.pressed)) {
          return 0;
        }
        // Very light lift — gray Material shadow stays quiet.
        return primary ? 1.0 : 0.5;
      }),
      shadowColor: WidgetStatePropertyAll(
        BrandTokens.ink.withValues(alpha: primary ? 0.12 : 0.08),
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
      backgroundBuilder: (context, states, child) {
        final shape = base.shape?.resolve(states);
        final BorderRadius radius;
        if (shape is RoundedRectangleBorder) {
          radius = shape.borderRadius.resolve(Directionality.of(context));
        } else if (shape is StadiumBorder) {
          radius = BorderRadius.circular(999);
        } else {
          radius = BorderRadius.circular(BrandButtonScope.radiusOf(context));
        }
        return _BrandButtonLayer(
          variant: variant,
          states: states,
          radius: radius,
          child: child ?? const SizedBox.shrink(),
        );
      },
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
    BorderRadius? borderRadius,
  }) {
    // Default = Apple-style button radius; ListRow passes BorderRadius.zero.
    final radius = borderRadius ?? BrandTokens.buttonBorderRadius;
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
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: radius),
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

/// Warstwa przycisku: matowe światło u góry + zaciemnienie dołu (bez
/// spekularnego błysku), po naciśnięciu treść 1 px niżej. Wibracja + fokus.
class _BrandButtonLayer extends StatefulWidget {
  final BrandButtonVariant variant;
  final Set<WidgetState> states;
  final BorderRadius radius;
  final Widget child;

  const _BrandButtonLayer({
    required this.variant,
    required this.states,
    required this.radius,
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
    final primary = variant == BrandButtonVariant.primary;

    // Clip to the button's own shape (nested formula / ListRow zero).
    final radius = widget.radius;
    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        // Treść dostaje pełny rozmiar przycisku → etykieta zostaje wyśrodkowana.
        fit: StackFit.passthrough,
        children: [
          Transform.translate(
            offset: Offset(0, pressed ? 1 : 0),
            child: widget.child,
          ),
          if (raised && !disabled && !pressed) ...[
            // Soft matte top lift — quiet, not plastic.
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
                        BrandTokens.onBrand.withValues(
                          alpha: primary ? 0.14 : 0.20,
                        ),
                        BrandTokens.onBrand.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Thin bottom edge only — no heavy gray band.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 1,
              child: IgnorePointer(
                child: ColoredBox(
                  color: BrandTokens.ink.withValues(
                    alpha: primary ? 0.16 : 0.10,
                  ),
                ),
              ),
            ),
          ],
          if (raised && pressed)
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
                        BrandTokens.ink.withValues(alpha: 0.14),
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
                    borderRadius: radius,
                    border: Border.all(
                      color: primary ? BrandTokens.onBrand : BrandTokens.brand,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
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

  /// Visual height (default [BrandTokens.tap] = 44).
  final double height;

  const BrandButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrandButtonVariant.primary,
    this.leadingPlus = false,
    this.horizontalPadding = 12,
    this.height = BrandTokens.tap,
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
    return SizedBox(
      height: height,
      child: TextButton(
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
          minimumSize: Size(height, height),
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
  final BorderRadius? borderRadius;

  const BrandTapSurface({
    super.key,
    required this.color,
    required this.onTap,
    required this.child,
    this.side = BorderSide.none,
    this.variant = BrandButtonVariant.flat,
    this.borderRadius,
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
        borderRadius: borderRadius ?? BrandTokens.buttonBorderRadius,
      ),
      child: child,
    );
  }
}

/// Wiersz listy / menu — ten sam cichy matowy 3D co Start (paper + secondary).
/// Rogi zostają kwadratowe (duże karty Start / listy — poza zaokrągleniem buttonów).
class BrandListRowSurface extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsetsGeometry margin;
  final Color color;

  const BrandListRowSurface({
    super.key,
    required this.onTap,
    required this.child,
    this.margin = const EdgeInsets.symmetric(
      horizontal: BrandTokens.gutter,
      vertical: 3,
    ),
    this.color = BrandTokens.paper,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: BrandButtonScope(
        flat: false,
        radius: 0,
        child: BrandTapSurface(
          color: color,
          variant: BrandButtonVariant.secondary,
          borderRadius: BorderRadius.zero,
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }
}
