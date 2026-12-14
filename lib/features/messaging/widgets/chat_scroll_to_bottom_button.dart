import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';
import 'package:coparentes/l10n/app_strings.dart';

/// Kwadratowy przycisk ↓, widoczny gdy użytkownik przewinął > 300 px w górę.
class ChatScrollToBottomButton extends StatefulWidget {
  final ScrollController controller;

  const ChatScrollToBottomButton({super.key, required this.controller});

  @override
  State<ChatScrollToBottomButton> createState() =>
      _ChatScrollToBottomButtonState();
}

class _ChatScrollToBottomButtonState extends State<ChatScrollToBottomButton> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void didUpdateWidget(ChatScrollToBottomButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!widget.controller.hasClients) {
      return;
    }
    final position = widget.controller.position;
    final show = position.maxScrollExtent - position.pixels > 300;
    if (show != _visible) {
      setState(() => _visible = show);
    }
  }

  void _goToBottom() {
    if (!widget.controller.hasClients) {
      return;
    }
    widget.controller.animateTo(
      widget.controller.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !_visible,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 150),
        child: Semantics(
          button: true,
          label: context.tr('Przewiń na dół'),
          child: Material(
            color: BrandTokens.paper,
            shape: RoundedRectangleBorder(
              borderRadius: BrandTokens.buttonBorderRadius,
              side: BrandTokens.hairline,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _goToBottom,
              borderRadius: BrandTokens.buttonBorderRadius,
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Text(
                    '↓',
                    style: TextStyle(
                      fontSize: 20,
                      height: 1,
                      color: BrandTokens.ink,
                    ),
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
