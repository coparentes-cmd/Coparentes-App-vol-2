import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';

/// Minimalna wysokość brzoskwiniowej karty nagłówka na podstronach
/// (Czat / Kalendarz / Finanse / Dokumenty) przy skali tekstu 1.0.
/// Start nie używa tej podłogi — wysokość wynika z treści.
/// Podłoga ≈ ← + tytuł + linia + slot mety (bez akcji expand).
/// Z akcjami [BrandExpandAddButton] wysokość rośnie z treści.
/// v7 belka is shorter (← + logo + rule); keep a modest floor for meta slot.
const double kBrandTabHeaderMinHeight = 88;

class BrandBackdrop extends StatelessWidget {
  final Widget child;
  const BrandBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: BrandTokens.bg,
      child: child,
    );
  }
}

/// Horizontal logo (sign + wordmark) in original colours. No cream pill (TD4 / T3).
///
/// On app [BrandTokens.bg]: place directly. On a coloured dashboard header: use
/// [BrandLogoTile] with [logoZnakAsset]. On other dark grounds (e.g. child grass):
/// wrap the sign in [BrandLogoTile] with [BrandTokens.card] fill.
class BrandLogo extends StatelessWidget {
  final double width;
  final double height;
  final BoxFit fit;

  /// Kept for call-site compatibility; cream pill removed in T3 (ignored).
  final bool onDarkBackground;

  const BrandLogo({
    super.key,
    this.width = 168,
    this.height = 54,
    this.fit = BoxFit.contain,
    this.onDarkBackground = false,
  });

  static const String assetPath = 'assets/branding/logo_poziome.png';
  static const String logoZnakAsset = 'assets/branding/logo_znak.png';

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: width,
          height: height,
          child: Image.asset(
            assetPath,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => Icon(
              Icons.family_restroom,
              size: height.clamp(24.0, 96.0) * 0.82,
              color: BrandTokens.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo tile for coloured headers / dark grounds (book §2): 46×46, pad 7, radius 10.
class BrandLogoTile extends StatelessWidget {
  final Color tileColor;
  final double size;
  final double padding;
  final double radius;
  final String assetPath;

  const BrandLogoTile({
    super.key,
    required this.tileColor,
    this.size = 46,
    this.padding = 7,
    this.radius = BrandTokens.radiusTile,
    this.assetPath = BrandLogo.logoZnakAsset,
  });

  @override
  Widget build(BuildContext context) {
    final inner = size - padding * 2;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Image.asset(
            assetPath,
            width: inner,
            height: inner,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              Icons.home_outlined,
              size: inner * 0.8,
              color: BrandTokens.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class BrandCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double? borderRadius;
  final List<BoxShadow>? boxShadow;
  final Border? border;
  const BrandCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.color,
    this.borderRadius,
    this.boxShadow,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? BrandTokens.paper,
        borderRadius: BorderRadius.circular(borderRadius ?? BrandTokens.radius),
        border: border ?? const Border.fromBorderSide(BrandTokens.hairline),
        boxShadow: boxShadow ?? const <BoxShadow>[],
      ),
      child: child,
    );
  }
}

/// Solid brand accent pill (gradient removed in Stage 1b).
class BrandGradientPill extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const BrandGradientPill({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BrandTokens.action,
        borderRadius: BrandTokens.buttonBorderRadius,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Separator sekcji: trzy cienkie linie — brand / brzoskwinia / brand.
class BrandTriLine extends StatelessWidget {
  /// Odstęp między liniami (px).
  final double gap;

  const BrandTriLine({super.key, this.gap = 2});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ColoredBox(
          color: BrandTokens.brand,
          child: SizedBox(height: BrandTokens.hairlineWidth),
        ),
        SizedBox(height: gap),
        const ColoredBox(
          color: BrandTokens.calendarFillA,
          child: SizedBox(height: BrandTokens.hairlineWidth),
        ),
        SizedBox(height: gap),
        const ColoredBox(
          color: BrandTokens.brand,
          child: SizedBox(height: BrandTokens.hairlineWidth),
        ),
      ],
    );
  }
}
