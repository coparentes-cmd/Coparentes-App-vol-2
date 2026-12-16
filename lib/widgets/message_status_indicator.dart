import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/brand_tokens.dart';
import '../utils/calendar_date_utils.dart';

/// WhatsApp-style receipt: two gray ticks = sent, two blue ticks = read.
class MessageReceiptFooter extends StatelessWidget {
  final Message message;
  final bool isMe;
  final DateTime sentAt;
  final bool onColoredBubble;

  const MessageReceiptFooter({
    super.key,
    required this.message,
    required this.isMe,
    required this.sentAt,
    this.onColoredBubble = false,
  });

  @override
  Widget build(BuildContext context) {
    final timeColor = onColoredBubble
        ? BrandTokens.actionFg.withValues(alpha: 0.78)
        : BrandTokens.muted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _formatTime(sentAt),
          style: TextStyle(fontSize: 11, color: timeColor),
        ),
        if (isMe) ...[
          const SizedBox(width: 4),
          _buildReceiptIcon(),
        ],
      ],
    );
  }

  Widget _buildReceiptIcon() {
    final pendingColor = onColoredBubble
        ? BrandTokens.actionFg.withValues(alpha: 0.65)
        : BrandTokens.muted;
    final sentColor = onColoredBubble
        ? BrandTokens.actionFg.withValues(alpha: 0.85)
        : BrandTokens.muted;

    if (!message.isDelivered) {
      return Icon(
        Icons.schedule,
        size: 12,
        color: pendingColor,
      );
    }

    // Read ticks: teal on light bubbles; light on teal (mine) bubbles.
    final readColor =
        onColoredBubble ? BrandTokens.onBrand : BrandTokens.action;
    return Icon(
      Icons.done_all,
      size: 14,
      color: message.isRead ? readColor : sentColor,
    );
  }

  String _formatTime(DateTime dt) => formatClockTime(dt);
}

String messageReceiptLabel(Message message, {required bool isMe}) {
  if (!isMe) {
    return 'Wiadomość';
  }
  if (!message.isDelivered) {
    return 'Wysyłanie…';
  }
  if (message.isRead) {
    return 'Odczytana';
  }
  return 'Wysłana';
}
