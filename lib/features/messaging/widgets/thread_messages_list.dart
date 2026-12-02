import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/models.dart';
import '../../../providers/calendar_provider.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/calendar_date_utils.dart';
import '../../../utils/messaging_helpers.dart';
import '../../../utils/swap_message_utils.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'message_bubble.dart';

class ThreadMessagesList extends StatelessWidget {
  final List<Message> messages;
  final String threadId;
  final String? threadCategory;
  final String? viewerUserId;
  final bool allowPrivateTags;
  final bool showSenderNames;
  final ScrollController? scrollController;

  const ThreadMessagesList({
    super.key,
    required this.messages,
    required this.threadId,
    this.threadCategory,
    required this.viewerUserId,
    this.allowPrivateTags = false,
    this.showSenderNames = false,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<CalendarProvider>();
    final lastActionableIndex = lastActionableMessageIndex(
      messages: messages,
      threadCategory: threadCategory,
      viewerUserId: viewerUserId,
      swaps: calendar.swapRequests,
      schedule: calendar.custodySchedule,
      exceptions: calendar.custodyExceptions,
    );

    final items = <_ChatListItem>[];
    DateTime? previousDay;
    for (var index = 0; index < messages.length; index++) {
      final message = messages[index];
      final day = DateTime(
        message.sentAt.year,
        message.sentAt.month,
        message.sentAt.day,
      );
      if (previousDay == null || !isSameCalendarDay(previousDay, day)) {
        items.add(_ChatListItem.separator(day));
        previousDay = day;
      }
      items.add(_ChatListItem.message(index));
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      itemCount: items.length,
      itemBuilder: (context, itemIndex) {
        final item = items[itemIndex];
        if (item.day != null) {
          return _DaySeparator(day: item.day!);
        }
        final index = item.messageIndex!;
        final message = messages[index];
        final isMe = message.senderId == viewerUserId;
        final group = messageGroupInfo(messages, index);

        return MessageBubble(
          message: message,
          threadId: threadId,
          threadCategory: threadCategory,
          threadMessages: messages,
          isMe: isMe,
          group: group,
          allowPrivateTags: allowPrivateTags,
          showSenderName: showSenderNames,
          keyboardAcceptAutofocus: index == lastActionableIndex,
        );
      },
    );
  }
}

class _ChatListItem {
  final DateTime? day;
  final int? messageIndex;

  const _ChatListItem.separator(this.day) : messageIndex = null;
  const _ChatListItem.message(this.messageIndex) : day = null;
}

class _DaySeparator extends StatelessWidget {
  final DateTime day;

  const _DaySeparator({required this.day});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: const BoxDecoration(
            color: BrandTokens.paper,
            border: Border.fromBorderSide(BrandTokens.hairline),
          ),
          child: Text(
            _dayLabel(context, day),
            style: BrandText.xs.copyWith(
              color: BrandTokens.muted,
              letterSpacing: 0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  String _dayLabel(BuildContext context, DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    if (isSameCalendarDay(day, today)) {
      return context.tr('Dziś');
    }
    if (isSameCalendarDay(day, yesterday)) {
      return context.tr('Wczoraj');
    }
    const months = [
      'stycznia',
      'lutego',
      'marca',
      'kwietnia',
      'maja',
      'czerwca',
      'lipca',
      'sierpnia',
      'września',
      'października',
      'listopada',
      'grudnia',
    ];
    final label = '${day.day} ${context.tr(months[day.month - 1])}';
    return day.year == now.year ? label : '$label ${day.year}';
  }
}
