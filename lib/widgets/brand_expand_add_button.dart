// From Uiverse.io by cssbuttons-io - https://uiverse.io/cssbuttons-io/massive-mayfly-74
// MIT License, Copyright (c) cssbuttons-io (cssbuttons.io)

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import '../utils/layout_utils.dart';

/// Pływające kółko „+” (Uiverse learn-more).
///
/// Rozwinięcie = najechanie myszą (web / desktop / symulator z kursorem).
/// Na dotyku (brak hover): pierwsze tapnięcie tylko pokazuje napis,
/// drugie — odpala akcję. Samo kliknięcie w spoczynku NIE otwiera flow.
class BrandExpandAddButton extends StatefulWidget {
  /// Lekko mniejszy od dawnego 48 (v7 polish).
  static const double diameter = 42;
  static const double _labelPadLeft = 16;
  static const double _labelPadRight = 8;

  final String label;
  final VoidCallback onPressed;

  /// Gdy null — znak „+”. Np. [Icons.search] dla Szukaj.
  final IconData? icon;

  const BrandExpandAddButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  static TextStyle get _labelStyle => BrandText.button.copyWith(
        color: BrandTokens.onBrand,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  static double measureExpandedWidth(String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: _labelStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return diameter + _labelPadLeft + painter.width + _labelPadRight;
  }

  static double overlayBottom(BuildContext context) {
    if (isExpandedBreakpoint(context)) {
      return BrandTokens.space8;
    }
    // Solidny dolny pasek (v7): wysokość bara + safe + mały odstęp.
    final safe =
        MediaQueryData.fromView(View.of(context)).viewPadding.bottom;
    return BrandTokens.tabHeight + safe + BrandTokens.space8;
  }

  static double listBottomPadding(BuildContext context) {
    return overlayBottom(context) + diameter + BrandTokens.space8;
  }

  /// Scaffold [FloatingActionButton] already insets 16 px; pad the rest so the
  /// circle clears the floating bottom nav ([overlayBottom]).
  static Widget asFab({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return Builder(
      builder: (context) {
        const scaffoldFabMargin = 16.0;
        final lift = overlayBottom(context) - scaffoldFabMargin;
        return Padding(
          padding: EdgeInsets.only(bottom: lift > 0 ? lift : 0),
          child: BrandExpandAddButton(
            label: label,
            onPressed: onPressed,
            icon: icon,
          ),
        );
      },
    );
  }

  @override
  State<BrandExpandAddButton> createState() => _BrandExpandAddButtonState();
}

class _BrandExpandAddButtonState extends State<BrandExpandAddButton> {
  bool _hover = false;
  bool _sticky = false;
  bool _hoverReady = false;
  Timer? _stickyTimer;
  Timer? _hoverReadyTimer;

  bool get _expanded => _hover || _sticky;

  static const _curve = Cubic(0.65, 0, 0.076, 1);

  Duration _duration(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);
  }

  @override
  void initState() {
    super.initState();
    // Po wejściu w zakładkę kursor często już stoi nad FAB — bez grace
    // od razu rozwija „Dodaj”. Ignoruj hover przez chwilę po mount.
    _hoverReadyTimer = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() => _hoverReady = true);
    });
  }

  @override
  void dispose() {
    _stickyTimer?.cancel();
    _hoverReadyTimer?.cancel();
    super.dispose();
  }

  void _setHover(bool value) {
    if (!_hoverReady && value) return;
    if (_hover == value) return;
    setState(() => _hover = value);
    if (value) {
      _stickyTimer?.cancel();
    }
  }

  void _revealSticky() {
    _stickyTimer?.cancel();
    setState(() => _sticky = true);
    _stickyTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || _hover) return;
      setState(() => _sticky = false);
    });
  }

  void _onTap() {
    // Jak :hover w CSS — najpierw widać napis, dopiero potem akcja.
    if (!_expanded) {
      HapticFeedback.selectionClick();
      _revealSticky();
      return;
    }
    _stickyTimer?.cancel();
    setState(() => _sticky = false);
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final duration = _duration(context);
    final expanded = _expanded;
    final fullWidth =
        BrandExpandAddButton.measureExpandedWidth(widget.label);

    return Semantics(
      button: true,
      label: widget.label,
      child: SizedBox(
        width: fullWidth,
        height: BrandExpandAddButton.diameter,
        child: MouseRegion(
          opaque: true,
          cursor: SystemMouseCursors.click,
          onEnter: (_) => _setHover(true),
          onExit: (_) => _setHover(false),
          onHover: (_) => _setHover(true),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerHover: (_) => _setHover(true),
            child: Stack(
              alignment: Alignment.centerRight,
              clipBehavior: Clip.none,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: _curve,
                    width: expanded
                        ? fullWidth
                        : BrandExpandAddButton.diameter,
                    height: BrandExpandAddButton.diameter,
                    decoration: BoxDecoration(
                      color: BrandTokens.brand,
                      borderRadius: BorderRadius.circular(
                        BrandExpandAddButton.diameter / 2,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: BrandExpandAddButton._labelPadLeft,
                  right: BrandExpandAddButton.diameter,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      duration: duration,
                      curve: _curve,
                      opacity: expanded ? 1 : 0,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: BrandExpandAddButton._labelStyle,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      // InkWell.onHover jest najpewniejszy na web + desktop.
                      onHover: (h) => _setHover(h),
                      onTap: _onTap,
                      borderRadius: BorderRadius.circular(
                        BrandExpandAddButton.diameter / 2,
                      ),
                      splashFactory: kIsWeb
                          ? InkSplash.splashFactory
                          : NoSplash.splashFactory,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: BrandExpandAddButton.diameter,
                  child: IgnorePointer(
                    child: Center(
                      child: widget.icon == null
                          ? Text(
                              '+',
                              style: BrandText.l.copyWith(
                                color: BrandTokens.onBrand,
                                fontWeight: FontWeight.w700,
                                height: 1,
                                // Larger glyph; circle diameter stays 42.
                                fontSize: 28,
                              ),
                            )
                          : Icon(
                              widget.icon,
                              size: 26,
                              color: BrandTokens.onBrand,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
