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

  @override
  Widget build(BuildContext context) {
    final textColor =
        onDarkBackground ? BrandTokens.creamLight : BrandTokens.ink;
    final markSize = height.clamp(24.0, 96.0);
    final spacing = height * 0.14;
    final fontSize = (height * 0.52).clamp(14.0, 34.0);

    final logo = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'assets/branding/coparentes-logo.png',
          width: markSize,
          height: markSize,
          fit: fit,
          errorBuilder: (_, __, ___) => Icon(
            Icons.family_restroom,
            size: markSize * 0.82,
            color: textColor,
          ),
        ),
        SizedBox(width: spacing),
        Text(
          'Coparentes',
          maxLines: 1,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: -0.8,
            height: 1,
          ),
        ),
      ],
    );

    return SizedBox(
      width: width,
      height: height,
      child: Align(
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: logo,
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
      decoration: const BoxDecoration(
        color: BrandTokens.action,
        borderRadius: BorderRadius.all(Radius.circular(BrandTokens.radius)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
