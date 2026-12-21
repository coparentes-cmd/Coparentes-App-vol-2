import 'package:flutter/material.dart';

/// Keeps a chat list on the newest message.
///
/// A plain [ListView] keeps the old offset when items are appended, so the
/// previous messages do not move up unless the list is scrolled again.
class ChatFollowScroll {
  ChatFollowScroll(this.controller);

  final ScrollController controller;

  /// Same distance used by the jump-to-bottom button: closer than this counts
  /// as watching the latest messages.
  static const double nearBottomPx = 300;

  static const Duration animationDuration = Duration(milliseconds: 220);

  bool stickToBottom = true;
  int _lastCount = 0;
  String? _lastMessageId;
  bool _opened = false;

  void attach() {
    controller.addListener(_onScroll);
  }

  void detach() {
    controller.removeListener(_onScroll);
  }

  void _onScroll() {
    if (!controller.hasClients) {
      return;
    }
    final position = controller.position;
    stickToBottom = position.maxScrollExtent - position.pixels <= nearBottomPx;
  }

  /// Call from build when the thread messages change.
  void syncMessages({
    required int count,
    required String? lastMessageId,
  }) {
    final changed = count != _lastCount || lastMessageId != _lastMessageId;
    final firstOpen = !_opened && count > 0;
    _lastCount = count;
    _lastMessageId = lastMessageId;
    if (!changed && !firstOpen) {
      return;
    }
    if (count == 0) {
      return;
    }
    if (!firstOpen && !stickToBottom) {
      return;
    }
    followLatest(animate: !firstOpen);
  }

  void followLatest({bool animate = true}) {
    stickToBottom = true;
    _opened = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToEnd(animate: animate);
      if (!animate) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToEnd(animate: false);
        });
      }
    });
  }

  void _scrollToEnd({required bool animate}) {
    if (!controller.hasClients) {
      return;
    }
    final target = controller.position.maxScrollExtent;
    if ((controller.position.pixels - target).abs() < 1) {
      return;
    }
    if (animate) {
      controller.animateTo(
        target,
        duration: animationDuration,
        curve: Curves.easeOut,
      );
      return;
    }
    controller.jumpTo(target);
  }
}
