import 'dart:async';
import 'dart:math' as math;

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';

import '../services/message_attachment_service.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import '../utils/layout_utils.dart';
import 'floating_bottom_nav_shell.dart';
import 'package:coparentes/l10n/app_strings.dart';

class MessageComposeBar extends StatefulWidget {
  final TextEditingController controller;
  final List<PendingMessageAttachment> pendingAttachments;
  final VoidCallback onPickAttachment;
  final ValueChanged<String> onRemoveAttachment;
  final VoidCallback? onSend;
  final bool sending;
  final ValueChanged<String>? onChanged;
  final List<String>? cyclingPlaceholderHints;
  final int cyclingIntervalSeconds;

  /// Kept for call-site parity with [MessageSendCountdownBar]; send UI is shared.
  // ignore: unused_field
  final bool childPanelChrome;

  const MessageComposeBar({
    super.key,
    required this.controller,
    required this.pendingAttachments,
    required this.onPickAttachment,
    required this.onRemoveAttachment,
    required this.onSend,
    this.sending = false,
    this.onChanged,
    this.cyclingPlaceholderHints,
    this.cyclingIntervalSeconds = 7,
    this.childPanelChrome = false,
  });

  @override
  State<MessageComposeBar> createState() => _MessageComposeBarState();
}

class _MessageComposeBarState extends State<MessageComposeBar>
    with SingleTickerProviderStateMixin {
  static const double _emojiPickerHeight = 256;
  final FocusNode _focusNode = FocusNode();
  int _hintIndex = 0;
  Timer? _hintTimer;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  bool _emojiShowing = false;

  bool get _canSend =>
      !widget.sending &&
      (widget.controller.text.trim().isNotEmpty ||
          widget.pendingAttachments.isNotEmpty);

  bool get _showCyclingPlaceholder =>
      widget.cyclingPlaceholderHints != null &&
      widget.cyclingPlaceholderHints!.isNotEmpty &&
      widget.controller.text.isEmpty;

  String get _currentPlaceholder {
    final hints = widget.cyclingPlaceholderHints;
    if (hints == null || hints.isEmpty) {
      return '';
    }
    return hints[_hintIndex % hints.length];
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _focusNode.addListener(_onFocusChanged);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
      value: 1,
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeInOut);
    _startHintTimer();
  }

  @override
  void didUpdateWidget(MessageComposeBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
    if (oldWidget.cyclingPlaceholderHints != widget.cyclingPlaceholderHints ||
        oldWidget.cyclingIntervalSeconds != widget.cyclingIntervalSeconds) {
      _hintTimer?.cancel();
      _hintIndex = 0;
      _fadeCtrl.value = 1;
      _startHintTimer();
    }
  }

  void _startHintTimer() {
    final hints = widget.cyclingPlaceholderHints;
    if (hints == null || hints.length <= 1) {
      return;
    }
    _hintTimer = Timer.periodic(
      Duration(seconds: widget.cyclingIntervalSeconds),
      (_) => unawaited(_nextHint()),
    );
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() {
      if (_focusNode.hasFocus && _emojiShowing) {
        _emojiShowing = false;
      }
    });
  }

  void _toggleEmojiPicker() {
    if (_emojiShowing) {
      setState(() => _emojiShowing = false);
      _focusNode.requestFocus();
      return;
    }
    _focusNode.unfocus();
    setState(() => _emojiShowing = true);
  }

  Future<void> _nextHint() async {
    if (!mounted || !_showCyclingPlaceholder) {
      return;
    }
    await _fadeCtrl.reverse();
    if (!mounted) {
      return;
    }
    setState(() {
      _hintIndex = (_hintIndex + 1) % widget.cyclingPlaceholderHints!.length;
    });
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _fadeCtrl.dispose();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold owns keyboard insets. Side safe-area keeps the send control
    // inside the visible phone width (iOS Safari notch / home indicator).
    // Phone dashboards use floating nav + extendBody — clear that capsule
    // explicitly (nested Scaffolds often leave padding.bottom too small).
    // Same breakpoint as [MessageSendCountdownBar] / parent rail vs nav.
    final safe = MediaQuery.paddingOf(context);
    final bottomClearance = isExpandedBreakpoint(context)
        ? safe.bottom
        : FloatingBottomNavShell.composeBottomClearance(context);

    final attachEnabled =
        widget.pendingAttachments.length < maxMessageAttachmentsPerMessage;

    return ColoredBox(
      color: BrandTokens.paper,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomClearance),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(
              height: 1,
              thickness: BrandTokens.hairlineWidth,
              color: BrandTokens.hair,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                8 + safe.left,
                2,
                8 + safe.right,
                2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.pendingAttachments.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.pendingAttachments
                            .map(
                              (attachment) => _ChipDeleteTapTarget(
                                onDeleted: () =>
                                    widget.onRemoveAttachment(attachment.id),
                                child: InputChip(
                                  avatar: const Icon(
                                    Icons.attach_file,
                                    size: 16,
                                    color: BrandTokens.olive,
                                  ),
                                  label: Text(
                                    '${attachment.name} (${formatAttachmentSize(attachment.sizeBytes)})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BrandTokens.buttonBorderRadius,
                                    side: const BorderSide(
                                      color: BrandTokens.hair,
                                    ),
                                  ),
                                  backgroundColor: BrandTokens.paper,
                                  onDeleted: () =>
                                      widget.onRemoveAttachment(attachment.id),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  AnimatedContainer(
                    key: const Key('message_compose_field'),
                    duration: const Duration(milliseconds: 120),
                    curve: Curves.easeOut,
                    constraints: const BoxConstraints(minHeight: 52),
                    decoration: BoxDecoration(
                      color: BrandTokens.paper,
                      borderRadius: BrandTokens.buttonBorderRadius,
                      border: Border.all(
                        color: _focusNode.hasFocus
                            ? BrandTokens.brand
                            : BrandTokens.hair,
                        width: _focusNode.hasFocus ? 2 : 1,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        TextField(
                          controller: widget.controller,
                          focusNode: _focusNode,
                          maxLines: 4,
                          minLines: 1,
                          textAlignVertical: TextAlignVertical.center,
                          textInputAction: TextInputAction.send,
                          cursorColor: BrandTokens.brand,
                          onSubmitted: (_) {
                            if (_canSend) {
                              widget.onSend?.call();
                            }
                          },
                          style: BrandText.s.copyWith(
                            color: BrandTokens.ink,
                          ),
                          decoration: InputDecoration(
                            hintText: _showCyclingPlaceholder ? null : '',
                            hintStyle: BrandText.s.copyWith(
                              color: BrandTokens.muted.withValues(alpha: 0.7),
                            ),
                            filled: false,
                            isDense: true,
                            contentPadding: EdgeInsets.fromLTRB(
                              92,
                              12,
                              52,
                              12,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                          onChanged: widget.onChanged,
                        ),
                        if (_showCyclingPlaceholder)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  92,
                                  12,
                                  52,
                                  12,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FadeTransition(
                                    opacity: _fadeAnim,
                                    child: Text(
                                      _currentPlaceholder,
                                      style: BrandText.s.copyWith(
                                        color: BrandTokens.muted
                                            .withValues(alpha: 0.7),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ComposeTapIcon(
                                tooltip: context.tr('Dodaj załącznik'),
                                icon: Icons.attach_file,
                                color: attachEnabled
                                    ? BrandTokens.olive
                                    : BrandTokens.muted,
                                iconSize: 22,
                                onPressed: attachEnabled
                                    ? widget.onPickAttachment
                                    : null,
                              ),
                              _ComposeTapIcon(
                                tooltip: context.tr('Emoji'),
                                icon: _emojiShowing
                                    ? Icons.keyboard_outlined
                                    : Icons.emoji_emotions_outlined,
                                color: _emojiShowing
                                    ? BrandTokens.action
                                    : BrandTokens.olive,
                                iconSize: 24,
                                onPressed: _toggleEmojiPicker,
                              ),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Keep the plane mounted while [sending] so the fly
                                // animation is not replaced by a spinner mid-flight
                                // (parents set sending synchronously in ThreadScreen).
                                _SendPlaneButton(
                                  key: const Key('message_compose_send'),
                                  enabled: _canSend,
                                  sending: widget.sending,
                                  onPressed: widget.onSend,
                                  tooltip: context.tr('Wyślij'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_emojiShowing)
              SizedBox(
                height: _emojiPickerHeight,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = math.max(
                      1,
                      (constraints.maxWidth / BrandTokens.tap).floor(),
                    );
                    return EmojiPicker(
                      textEditingController: widget.controller,
                      onBackspacePressed: () {
                        setState(() {});
                      },
                      config: Config(
                        height: _emojiPickerHeight,
                        checkPlatformCompatibility: true,
                        locale: const Locale('en'),
                        emojiViewConfig: EmojiViewConfig(
                          columns: columns,
                          backgroundColor: BrandTokens.paper,
                          emojiSizeMax: 28 *
                              (foundation.defaultTargetPlatform ==
                                      TargetPlatform.iOS
                                  ? 1.20
                                  : 1.0),
                        ),
                        categoryViewConfig: CategoryViewConfig(
                          initCategory: Category.SMILEYS,
                          tabBarHeight: BrandTokens.tap,
                          backgroundColor: BrandTokens.paper,
                          indicatorColor: BrandTokens.action,
                          iconColorSelected: BrandTokens.action,
                          backspaceColor: BrandTokens.action,
                          customCategoryView: (
                            config,
                            state,
                            tabController,
                            pageController,
                          ) {
                            return _EmojiCategoryTapBar(
                              config: config,
                              state: state,
                              tabController: tabController,
                              pageController: pageController,
                            );
                          },
                        ),
                        bottomActionBarConfig: BottomActionBarConfig(
                          backgroundColor: BrandTokens.action,
                          buttonIconColor: BrandTokens.actionFg,
                          customBottomActionBar: (
                            config,
                            state,
                            showSearchView,
                          ) {
                            return _EmojiBottomActionBar(
                              config: config,
                              state: state,
                              showSearchView: showSearchView,
                            );
                          },
                        ),
                        searchViewConfig: const SearchViewConfig(
                          backgroundColor: BrandTokens.paper,
                          buttonIconColor: BrandTokens.muted,
                          hintText: 'Search emoji',
                        ),
                        skinToneConfig: const SkinToneConfig(
                          indicatorColor: BrandTokens.action,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Default emoji search sits in a 40 px CircleAvatar. Keep that look and
/// give the search control a 44 px field.
class _EmojiBottomActionBar extends StatelessWidget {
  final Config config;
  final EmojiViewState state;
  final VoidCallback showSearchView;

  const _EmojiBottomActionBar({
    required this.config,
    required this.state,
    required this.showSearchView,
  });

  @override
  Widget build(BuildContext context) {
    final bar = config.bottomActionBarConfig;
    return Container(
      color: bar.backgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (bar.showSearchViewButton)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: showSearchView,
              child: SizedBox(
                width: BrandTokens.tap,
                height: BrandTokens.tap,
                child: Center(
                  child: IgnorePointer(
                    child: CircleAvatar(
                      backgroundColor: bar.buttonColor,
                      child: SearchButton(
                        config,
                        showSearchView,
                        bar.buttonIconColor,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox.shrink(),
          if (bar.showBackspaceButton)
            BackspaceButton(
              config,
              state.onBackspacePressed,
              state.onBackspaceLongPressed,
              bar.buttonIconColor,
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

/// Category tabs stay at least 44×44 even when the bar is narrow.
class _EmojiCategoryTapBar extends StatelessWidget {
  final Config config;
  final EmojiViewState state;
  final TabController tabController;
  final PageController pageController;

  const _EmojiCategoryTapBar({
    required this.config,
    required this.state,
    required this.tabController,
    required this.pageController,
  });

  @override
  Widget build(BuildContext context) {
    final categories = state.categoryEmoji;
    return ColoredBox(
      color: config.categoryViewConfig.backgroundColor,
      child: SizedBox(
        height: BrandTokens.tap,
        child: AnimatedBuilder(
          animation: tabController,
          builder: (context, _) {
            return ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final selected = tabController.index == index;
                return SizedBox(
                  width: BrandTokens.tap,
                  height: BrandTokens.tap,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: BrandTokens.tap,
                      minHeight: BrandTokens.tap,
                    ),
                    onPressed: () {
                      tabController.animateTo(index);
                      pageController.jumpToPage(index);
                    },
                    icon: Icon(
                      getIconForCategory(
                        config.categoryViewConfig.categoryIcons,
                        categories[index].category,
                      ),
                      color: selected
                          ? config.categoryViewConfig.iconColorSelected
                          : config.categoryViewConfig.iconColor,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Teal send control: paper-plane icon that flies out then returns.
class _SendPlaneButton extends StatefulWidget {
  final bool enabled;
  final bool sending;
  final VoidCallback? onPressed;
  final String tooltip;

  const _SendPlaneButton({
    super.key,
    required this.enabled,
    required this.onPressed,
    required this.tooltip,
    this.sending = false,
  });

  @override
  State<_SendPlaneButton> createState() => _SendPlaneButtonState();
}

class _SendPlaneButtonState extends State<_SendPlaneButton>
    with TickerProviderStateMixin {
  late final AnimationController _fly;
  late final AnimationController _return;
  late final Animation<Offset> _flyOffset;
  late final Animation<double> _flyRotate;
  late final Animation<double> _flyScale;
  late final Animation<double> _flyOpacity;
  late final Animation<Offset> _returnOffset;
  late final Animation<double> _returnScale;
  late final Animation<double> _returnOpacity;
  bool _busy = false;
  bool _isFlying = false;
  bool _returning = false;

  @override
  void initState() {
    super.initState();
    _fly = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _return = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Wind-up then fly up-right (matches provided CSS send-fly).
    _flyOffset = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(begin: Offset.zero, end: const Offset(-0.12, 0.12)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween(
            begin: const Offset(-0.12, 0.12), end: const Offset(1.4, -1.4)),
        weight: 80,
      ),
    ]).animate(CurvedAnimation(parent: _fly, curve: Curves.easeIn));
    _flyRotate = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 0.07), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.07, end: -0.21), weight: 80),
    ]).animate(_fly);
    _flyScale = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(1), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0.5), weight: 80),
    ]).animate(_fly);
    _flyOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(1), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 45),
    ]).animate(_fly);

    _returnOffset = Tween(
      begin: const Offset(-0.7, 0.7),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _return, curve: Curves.easeOut));
    _returnScale = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _return, curve: Curves.easeOut),
    );
    _returnOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _return, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _fly.dispose();
    _return.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_busy ||
        widget.sending ||
        !widget.enabled ||
        widget.onPressed == null) {
      return;
    }
    _busy = true;
    // Fire send without awaiting so the fly animation can run even when the
    // parent sets `sending: true` on the same frame (ThreadScreen).
    widget.onPressed!();

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _busy = false;
      if (mounted) setState(() {});
      return;
    }

    setState(() => _isFlying = true);
    await _fly.forward(from: 0);
    if (!mounted) return;
    _fly.reset();
    setState(() => _isFlying = false);

    // If the network send is still in flight, hold on a spinner instead of
    // returning the plane early — then resume return when sending clears.
    if (widget.sending) {
      setState(() {});
      return;
    }
    await _finishReturn();
  }

  @override
  void didUpdateWidget(_SendPlaneButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sending && !widget.sending && _busy && !_isFlying) {
      // Send finished after fly — bring the plane back.
      unawaited(_finishReturn());
    }
  }

  Future<void> _finishReturn() async {
    if (_returning || !mounted) return;
    _returning = true;
    await _return.forward(from: 0);
    if (!mounted) return;
    _return.reset();
    _returning = false;
    _busy = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final canTap = widget.enabled && !_busy && !widget.sending;
    final activeLook = widget.enabled || _busy || widget.sending;
    final showSpinner = widget.sending &&
        !_isFlying &&
        !_fly.isAnimating &&
        !_return.isAnimating;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: canTap,
        label: widget.tooltip,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: canTap ? _handleTap : null,
            child: SizedBox(
              width: 44,
              height: 44,
              // Allow the plane to fly outside the 44×44 hit target.
              child: OverflowBox(
                maxWidth: 120,
                maxHeight: 120,
                alignment: Alignment.center,
                child: showSpinner
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: BrandTokens.action,
                        ),
                      )
                    : AnimatedBuilder(
                        animation: Listenable.merge([_fly, _return]),
                        builder: (context, child) {
                          final Offset offset;
                          final double rotate;
                          final double scale;
                          final double opacity;
                          if (_isFlying || _fly.isAnimating) {
                            offset = _flyOffset.value;
                            rotate = _flyRotate.value;
                            scale = _flyScale.value;
                            opacity = _flyOpacity.value;
                          } else if (_return.isAnimating || _return.value > 0) {
                            offset = _returnOffset.value;
                            rotate = 0;
                            scale = _returnScale.value;
                            opacity = _returnOpacity.value;
                          } else {
                            offset = Offset.zero;
                            rotate = 0;
                            scale = 1;
                            opacity = 1;
                          }
                          return Center(
                            child: Opacity(
                              opacity: opacity,
                              child: Transform.translate(
                                offset: Offset(offset.dx * 36, offset.dy * 36),
                                child: Transform.rotate(
                                  angle: rotate,
                                  child: Transform.scale(
                                    scale: scale,
                                    child: child,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        child: Icon(
                          Icons.send_rounded,
                          size: 28,
                          color: activeLook
                              ? BrandTokens.action
                              : BrandTokens.muted,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// InputChip delete hit is capped near half the chip (~38 px on a short label).
/// Overlay a 44 px delete field without changing the chip look.
class _ChipDeleteTapTarget extends StatelessWidget {
  final VoidCallback onDeleted;
  final Widget child;

  const _ChipDeleteTapTarget({
    required this.onDeleted,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        child,
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: BrandTokens.tap,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDeleted,
          ),
        ),
      ],
    );
  }
}

/// Tap target for emoji / attachment (default 44×44).
class _ComposeTapIcon extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final double iconSize;

  const _ComposeTapIcon({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: SizedBox(
          width: 44,
          height: 44,
          child: InkWell(
            onTap: onPressed,
            child: Icon(icon, size: iconSize, color: color),
          ),
        ),
      ),
    );
  }
}
