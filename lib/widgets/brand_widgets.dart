import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';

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

class BrandLogo extends StatelessWidget {
  final double width;
  final double height;
  final BoxFit fit;
  final bool onDarkBackground;
  const BrandLogo({
    super.key,
    this.width = 168,
    this.height = 54,
    this.fit = BoxFit.contain,
    this.onDarkBackground = false,
  });

  /// Horizontal logo (sign + wordmark). Recoloured Stage 1c per guidelines §2.
  static const String _assetPath = 'assets/branding/logo_poziome.png';

  /// Cream pill on dark grounds — guidelines §2 (only allowed rounded container).
  static const EdgeInsets _pillPadding =
      EdgeInsets.symmetric(horizontal: 30, vertical: 16);

  @override
  Widget build(BuildContext context) {
    final fallbackColor =
        onDarkBackground ? BrandTokens.creamLight : BrandTokens.ink;

    final image = SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        _assetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Icon(
          Icons.family_restroom,
          size: height.clamp(24.0, 96.0) * 0.82,
          color: fallbackColor,
        ),
      ),
    );

    Widget child = image;

    if (onDarkBackground) {
      // Fully rounded ends (§2 logo pill); BrandTokens.radius stays 0 elsewhere.
      child = DecoratedBox(
        decoration: BoxDecoration(
          color: BrandTokens.creamLight,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: _pillPadding,
          child: child,
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: child,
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
      decoration: const BoxDecoration(
        color: BrandTokens.action,
        borderRadius: BorderRadius.all(Radius.circular(BrandTokens.radius)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
