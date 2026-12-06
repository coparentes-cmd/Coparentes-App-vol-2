import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';

/// Brand forward affordance (→) with fly-right / pop-back animation.
///
/// Bump [playToken] (e.g. on row tap) to replay. Not used for chat send.
class AnimatedForwardArrow extends StatefulWidget {
  final Color color;
  final double size;

  /// Increment to trigger fly + return (decorative use inside larger taps).
  final int playToken;

  const AnimatedForwardArrow({
    super.key,
    this.color = BrandTokens.ink,
    this.size = 22,
    this.playToken = 0,
  });

  @override
  State<AnimatedForwardArrow> createState() => _AnimatedForwardArrowState();
}

class _AnimatedForwardArrowState extends State<AnimatedForwardArrow>
    with TickerProviderStateMixin {
  late final AnimationController _fly;
  late final AnimationController _return;
  late final Animation<double> _flyX;
  late final Animation<double> _flyOpacity;
  late final Animation<double> _returnScale;
  late final Animation<double> _returnOpacity;
  bool _isFlying = false;

  @override
  void initState() {
    super.initState();
    _fly = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _return = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // 0 → wind-up left, then shoot right (matches provided CSS).
    _flyX = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -4), weight: 25),
      TweenSequenceItem(tween: Tween(begin: -4, end: 40), weight: 75),
    ]).animate(CurvedAnimation(parent: _fly, curve: Curves.easeIn));
    _flyOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(1), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 45),
    ]).animate(_fly);

    _returnScale = Tween(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _return, curve: Curves.easeOut),
    );
    _returnOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _return, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedForwardArrow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playToken != widget.playToken && widget.playToken > 0) {
      _play();
    }
  }

  @override
  void dispose() {
    _fly.dispose();
    _return.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    if (!mounted) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    if (_fly.isAnimating || _return.isAnimating) {
      return;
    }
    setState(() => _isFlying = true);
    await _fly.forward(from: 0);
    _fly.reset();
    if (!mounted) {
      return;
    }
    setState(() => _isFlying = false);
    await _return.forward(from: 0);
    _return.reset();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size + 8,
      height: widget.size + 8,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: Listenable.merge([_fly, _return]),
          builder: (context, child) {
            final double dx;
            final double scale;
            final double opacity;
            if (_isFlying || _fly.isAnimating) {
              dx = _flyX.value;
              scale = 1;
              opacity = _flyOpacity.value;
            } else if (_return.isAnimating || _return.value > 0) {
              dx = 0;
              scale = _returnScale.value;
              opacity = _returnOpacity.value;
            } else {
              dx = 0;
              scale = 1;
              opacity = 1;
            }
            return Center(
              child: Opacity(
                opacity: opacity,
                child: Transform.translate(
                  offset: Offset(dx, 0),
                  child: Transform.scale(
                    scale: scale,
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: Icon(
            Icons.arrow_forward,
            size: widget.size,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}
