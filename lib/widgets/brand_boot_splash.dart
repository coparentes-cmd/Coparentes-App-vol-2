import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';
import 'brand_widgets.dart';

/// Muslin boot splash: large logo znak spinning as a thick 3D tile.
///
/// When [settle] flips to true, the spin finishes to a front-facing pose
/// (angle ≡ 0), then [onSettled] is called — so the splash never cuts mid-turn.
class BrandBootSplash extends StatefulWidget {
  const BrandBootSplash({
    super.key,
    this.logoWidth = 168,
    this.settle = false,
    this.onSettled,
  });

  /// Logical width of the sign (larger than dashboard tile).
  final double logoWidth;

  /// When true, complete the current turn to front and invoke [onSettled].
  final bool settle;

  final VoidCallback? onSettled;

  @override
  State<BrandBootSplash> createState() => _BrandBootSplashState();
}

class _BrandBootSplashState extends State<BrandBootSplash>
    with SingleTickerProviderStateMixin {
  /// Slightly brisk: one full turn every 1.6 s.
  static const _turnDuration = Duration(milliseconds: 1600);

  /// Extrusion slices behind the face (plastic “thickness”).
  static const int _depthSlices = 7;
  static const double _sliceGap = 2.4;

  late final AnimationController _spin;
  bool _settling = false;
  bool _settledNotified = false;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this, duration: _turnDuration)..repeat();
    if (widget.settle) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _beginSettle());
    }
  }

  @override
  void didUpdateWidget(covariant BrandBootSplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settle && !oldWidget.settle) {
      _beginSettle();
    }
  }

  Future<void> _beginSettle() async {
    if (_settling || _settledNotified) {
      return;
    }
    _settling = true;

    // Stop seamless repeat; animate remaining fraction up to 1.0 (= front).
    final progress = _spin.value;
    _spin.stop();
    _spin.value = progress;

    final remaining = (1.0 - progress).clamp(0.0, 1.0);
    if (remaining < 0.001) {
      _spin.value = 0;
      _notifySettled();
      return;
    }

    // Finish the turn a bit quicker than full-speed spin.
    final ms = math.max(
      180,
      (_turnDuration.inMilliseconds * remaining * 0.85).round(),
    );
    try {
      await _spin.animateTo(
        1.0,
        duration: Duration(milliseconds: ms),
        curve: Curves.easeOutCubic,
      );
    } catch (_) {
      // Disposed during settle.
      return;
    }
    if (!mounted) {
      return;
    }
    _spin.value = 0; // exact front
    _notifySettled();
  }

  void _notifySettled() {
    if (_settledNotified) {
      return;
    }
    _settledNotified = true;
    widget.onSettled?.call();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Widget _logoImage(double height) {
    return Image.asset(
      // Hi-res raster for large boot splash (1x tile is only 46×32).
      'assets/branding/logo_znak_boot.png',
      width: widget.logoWidth,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Image.asset(
        BrandLogo.logoZnakAsset,
        width: widget.logoWidth,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }

  Matrix4 _spinTransform(double angle, {double z = 0}) {
    return Matrix4.identity()
      ..setEntry(3, 2, 0.0024) // stronger perspective
      ..rotateY(angle)
      ..translateByDouble(0.0, 0.0, z, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.logoWidth * (32 / 46);
    final logo = _logoImage(height);

    return ColoredBox(
      color: BrandTokens.bg,
      child: Center(
        child: Semantics(
          label: 'Coparentes, ładowanie',
          child: AnimatedBuilder(
            animation: _spin,
            builder: (context, child) {
              // value 0 and 1 → front-facing.
              final turn = _spin.value % 1.0;
              final angle = turn * 2 * math.pi;
              final facing = math.cos(angle).abs().clamp(0.0, 1.0);
              final edge = 1.0 - facing;

              return SizedBox(
                width: widget.logoWidth + 48,
                height: height + 56,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Soft ground shadow — shifts with yaw, shrinks edge-on.
                    Transform.translate(
                      offset: Offset(math.sin(angle) * 10, height * 0.42),
                      child: Opacity(
                        opacity: 0.14 + 0.16 * facing,
                        child: Container(
                          width: widget.logoWidth * (0.42 + 0.38 * facing),
                          height: 14 + 6 * facing,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(40),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 22,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Extruded body — dark slices behind the face.
                    for (var i = _depthSlices; i >= 1; i--)
                      Transform(
                        alignment: Alignment.center,
                        transform: _spinTransform(
                          angle,
                          z: -i * _sliceGap,
                        ),
                        child: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                            Color.lerp(
                              BrandTokens.brand,
                              Colors.black,
                              0.35 + 0.08 * (i / _depthSlices),
                            )!.withValues(alpha: 0.55 + 0.05 * edge),
                            BlendMode.srcATop,
                          ),
                          child: child,
                        ),
                      ),

                    // Lit face.
                    Transform(
                      alignment: Alignment.center,
                      transform: _spinTransform(angle),
                      child: ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          Colors.black.withValues(alpha: 0.22 * edge),
                          BlendMode.srcATop,
                        ),
                        child: child,
                      ),
                    ),

                    // Specular gloss strip on the face (quiet).
                    Transform(
                      alignment: Alignment.center,
                      transform: _spinTransform(angle, z: 1.2),
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.10 * facing,
                          child: Align(
                            alignment: const Alignment(0, -0.35),
                            child: Container(
                              width: widget.logoWidth * 0.72,
                              height: height * 0.28,
                              decoration: BoxDecoration(
                                borderRadius: BrandTokens.buttonBorderRadius,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.0),
                                    Colors.white.withValues(alpha: 0.85),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            child: logo,
          ),
        ),
      ),
    );
  }
}
