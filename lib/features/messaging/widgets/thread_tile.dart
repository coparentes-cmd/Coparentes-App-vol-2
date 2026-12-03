import 'package:flutter/material.dart';

import '../../../config/messaging_categories.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/calendar_date_utils.dart';
import '../../../utils/messaging_helpers.dart';
import '../../../utils/swap_message_utils.dart';
import '../../../widgets/message_tag_widgets.dart';
import 'e2e_message_text.dart';

class ThreadTile extends StatelessWidget {
  final MessageThread thread;
  final String? viewerUserId;
  final Set<String> userTags;
  final bool selected;
  final VoidCallback onTap;

  const ThreadTile({
    super.key,
    required this.thread,
    required this.viewerUserId,
    this.userTags = const {},
    this.selected = false,
    required this.onTap,
  });

  bool get _hasUnread {
    if (viewerUserId == null) {
      return thread.hasUnread;
    }
    return threadHasUnreadForViewer(thread, viewerUserId!);
  }

  int get _unreadCount {
    if (viewerUserId == null) {
      return thread.hasUnread ? 1 : 0;
    }
    return thread.messages
        .where((m) => messageIsUnreadForViewer(m, viewerUserId!))
        .length;
  }

  bool _isSystemPreview(Message? message) {
    if (message == null) {
      return false;
    }
    if (message.messageType == 'system') {
      return true;
    }
    return isSwapRequestMessage(message.content) ||
        isScheduleProposalMessage(message.content) ||
        isExceptionRequestMessage(message.content);
  }

  @override
  Widget build(BuildContext context) {
    final lastMsg = thread.messages.isNotEmpty ? thread.messages.last : null;
    final unread = _hasUnread;
    final unreadCount = _unreadCount;

    return Material(
      color: selected
          ? BrandTokens.ink.withValues(alpha: 0.06)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: BrandTokens.gutter,
            vertical: 14,
          ),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: BrandTokens.hair,
                width: BrandTokens.hairlineWidth,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(threadListTitle(thread)),
                      style: BrandText.s.copyWith(
                        color: BrandTokens.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (lastMsg != null)
                      Row(
                        children: [
                          if (_isSystemPreview(lastMsg))
                            Text(
                              '${context.tr('Z kalendarza:')} ',
                              style: BrandText.s.copyWith(
                                color: BrandTokens.muted,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          Expanded(
                            child: E2eMessageText(
                              message: lastMsg,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BrandText.s.copyWith(
                                color: BrandTokens.muted,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (userTags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: userTags
                            .map(
                              (tag) => MessageTagChip(
                                tag: tag,
                                compact: true,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatThreadListTime(context, thread.lastActivity),
                    style: BrandText.xs.copyWith(
                      color: unread ? BrandTokens.action : BrandTokens.muted,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (unread && unreadCount > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      color: BrandTokens.accent,
                      child: Text(
                        unreadCount > 99 ? '99+' : '$unreadCount',
                        style: BrandText.xs.copyWith(
                          color: BrandTokens.ink,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatThreadListTime(BuildContext context, DateTime dt) {
    final now = DateTime.now();
    final local = dt.toLocal();
    if (isSameCalendarDay(local, now)) {
      return formatClockTime(local);
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (isSameCalendarDay(local, yesterday)) {
      return context.tr('Wczoraj');
    }
    return '${local.day.toString().padLeft(2, '0')}.${local.month.toString().padLeft(2, '0')}';
  }
}
