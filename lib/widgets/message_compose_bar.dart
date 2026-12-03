import 'dart:async';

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

  /// Child panel: no floating-nav clearance; text-only dark-green send.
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
      return 'Wiadomość';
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
      _hintIndex =
          (_hintIndex + 1) % widget.cyclingPlaceholderHints!.length;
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
    final bottomClearance = widget.childPanelChrome
        ? safe.bottom
        : isExpandedBreakpoint(context)
            ? safe.bottom
            : FloatingBottomNavShell.contentBottomInset(context);

    final attachEnabled = widget.pendingAttachments.length <
        maxMessageAttachmentsPerMessage;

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
                8,
                8 + safe.right,
                10,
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
                              (attachment) => InputChip(
                                avatar: const Icon(
                                  Icons.attach_file,
                                  size: 16,
                                  color: BrandTokens.olive,
                                ),
                                label: Text(
                                  '${attachment.name} (${formatAttachmentSize(attachment.sizeBytes)})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                  side: BorderSide(color: BrandTokens.hair),
                                ),
                                backgroundColor: BrandTokens.paper,
                                onDeleted: () =>
                                    widget.onRemoveAttachment(attachment.id),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          decoration: BoxDecoration(
                            color: BrandTokens.bg,
                            border: Border.all(
                              color: _focusNode.hasFocus
                                  ? BrandTokens.action
                                  : BrandTokens.hair,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _ComposeTapIcon(
                                tooltip: context.tr('Emoji'),
                                icon: _emojiShowing
                                    ? Icons.keyboard_outlined
                                    : Icons.emoji_emotions_outlined,
                                color: _emojiShowing
                                    ? BrandTokens.action
                                    : BrandTokens.olive,
                                iconSize: 22,
                                onPressed: _toggleEmojiPicker,
                              ),
                              Expanded(
                                child: Stack(
                                  children: [
                                    TextField(
                                      controller: widget.controller,
                                      focusNode: _focusNode,
                                      maxLines: 5,
                                      minLines:
                                          _showCyclingPlaceholder ? 2 : 1,
                                      textAlignVertical: TextAlignVertical.top,
                                      textInputAction: TextInputAction.send,
                                      onSubmitted: (_) {
                                        if (_canSend) {
                                          widget.onSend?.call();
                                        }
                                      },
                                      style: BrandText.m
                                          .copyWith(color: BrandTokens.ink),
                                      decoration: InputDecoration(
                                        hintText: _showCyclingPlaceholder
                                            ? null
                                            : context.tr('Wiadomość'),
                                        hintStyle: BrandText.s.copyWith(
                                          color: BrandTokens.muted,
                                        ),
                                        filled: false,
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.fromLTRB(
                                          0,
                                          12,
                                          0,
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
                                            padding:
                                                const EdgeInsets.fromLTRB(
                                              0,
                                              12,
                                              0,
                                              12,
                                            ),
                                            child: Align(
                                              alignment: Alignment.topLeft,
                                              child: FadeTransition(
                                                opacity: _fadeAnim,
                                                child: Text(
                                                  _currentPlaceholder,
                                                  style: BrandText.s.copyWith(
                                                    color: BrandTokens.muted,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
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
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (widget.sending)
                        const SizedBox(
                          width: 64,
                          height: 44,
                          child: Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      else if (widget.childPanelChrome)
                        SizedBox(
                          height: 44,
                          child: TextButton(
                            key: const Key('message_compose_send'),
                            onPressed: _canSend ? widget.onSend : null,
                            style: TextButton.styleFrom(
                              foregroundColor: BrandTokens.brand,
                              disabledForegroundColor:
                                  BrandTokens.brand.withValues(alpha: 0.4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              minimumSize: const Size(64, 44),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              textStyle: BrandText.m.copyWith(
                                fontWeight: FontWeight.w700,
                                fontVariations: const [
                                  FontVariation('wght', 700),
                                ],
                              ),
                            ),
                            child: Text(context.tr('Wyślij')),
                          ),
                        )
                      else
                        SizedBox(
                          height: 44,
                          child: FilledButton(
                            key: const Key('message_compose_send'),
                            onPressed: _canSend ? widget.onSend : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: BrandTokens.action,
                              foregroundColor: BrandTokens.actionFg,
                              disabledBackgroundColor: BrandTokens.parentASoft,
                              disabledForegroundColor: BrandTokens.muted,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              minimumSize: const Size(64, 44),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              textStyle: BrandText.s.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: Text(context.tr('Wyślij')),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (_emojiShowing)
              SizedBox(
                height: _emojiPickerHeight,
                child: EmojiPicker(
                  textEditingController: widget.controller,
                  onBackspacePressed: () {
                    setState(() {});
                  },
                  config: Config(
                    height: _emojiPickerHeight,
                    checkPlatformCompatibility: true,
                    locale: const Locale('en'),
                    emojiViewConfig: EmojiViewConfig(
                      backgroundColor: BrandTokens.paper,
                      emojiSizeMax: 28 *
                          (foundation.defaultTargetPlatform ==
                                  TargetPlatform.iOS
                              ? 1.20
                              : 1.0),
                    ),
                    categoryViewConfig: const CategoryViewConfig(
                      initCategory: Category.SMILEYS,
                      backgroundColor: BrandTokens.paper,
                      indicatorColor: BrandTokens.action,
                      iconColorSelected: BrandTokens.action,
                      backspaceColor: BrandTokens.action,
                    ),
                    bottomActionBarConfig: const BottomActionBarConfig(
                      backgroundColor: BrandTokens.action,
                      buttonIconColor: BrandTokens.actionFg,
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
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fixed 44×44 tap target for emoji / keyboard toggle.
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
