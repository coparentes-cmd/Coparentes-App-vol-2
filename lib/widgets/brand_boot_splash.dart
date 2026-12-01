import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';
import 'brand_widgets.dart';

/// Muslin boot splash: large logo znak rotating about its vertical axis.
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
    final ms = math.max(180, (_turnDuration.inMilliseconds * remaining * 0.85).round());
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

  @override
  Widget build(BuildContext context) {
    final height = widget.logoWidth * (32 / 46);
    return ColoredBox(
      color: BrandTokens.bg,
      child: Center(
        child: Semantics(
          label: 'Coparentes, ładowanie',
          child: AnimatedBuilder(
            animation: _spin,
            builder: (context, child) {
              // Perspective + Y-axis spin (“wokół własnej osi”).
              // value 0 and 1 → front-facing.
              final turn = _spin.value % 1.0;
              final transform = Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(turn * 2 * math.pi);
              return Transform(
                alignment: Alignment.center,
                transform: transform,
                child: child,
              );
            },
            child: Image.asset(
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
            ),
          ),
        ),
      ),
    );
  }
}
