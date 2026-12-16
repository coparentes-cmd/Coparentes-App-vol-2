import 'package:flutter/material.dart';

import '../../../../config/messaging_categories.dart';
import '../../../../l10n/app_strings.dart';
import '../../../../models/models.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../utils/messaging_helpers.dart';
import '../../messaging/widgets/e2e_message_text.dart';

class MessageThreadPreview extends StatelessWidget {
  final MessageThread thread;
  final String? viewerUserId;
  final VoidCallback onTap;

  const MessageThreadPreview({
    super.key,
    required this.thread,
    this.viewerUserId,
    required this.onTap,
  });

  bool get _hasUnread {
    if (viewerUserId == null) {
      return thread.hasUnread;
    }
    return threadHasUnreadForViewer(thread, viewerUserId!);
  }

  @override
  Widget build(BuildContext context) {
    final lastMsg = thread.messages.isNotEmpty ? thread.messages.last : null;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BrandTokens.gutter,
        vertical: BrandTokens.space4,
      ),
      child: Material(
        color: BrandTokens.paper,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: BrandTokens.tap),
            child: Padding(
              padding: const EdgeInsets.all(BrandTokens.space12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    color: thread.categoryColor.withValues(alpha: 0.1),
                    child: Icon(
                      thread.categoryIcon,
                      color: thread.categoryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: BrandTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                context.tr(threadListTitle(thread)),
                                style: BrandText.bodyStrong.copyWith(
                                  fontWeight: _hasUnread
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: BrandTokens.olive,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              _formatTime(thread.lastActivity),
                              style: BrandText.tag.copyWith(
                                color: BrandTokens.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: BrandTokens.space4),
                        if (lastMsg != null)
                          Row(
                            children: [
                              Text(
                                '${lastMsg.senderName}: ',
                                style: BrandText.small.copyWith(
                                  color: _hasUnread
                                      ? BrandTokens.olive
                                      : BrandTokens.muted,
                                  fontWeight: _hasUnread
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                                ),
                              ),
                              Expanded(
                                child: E2eMessageText(
                                  message: lastMsg,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: BrandText.small.copyWith(
                                    color: _hasUnread
                                        ? BrandTokens.olive
                                        : BrandTokens.muted,
                                    fontWeight: _hasUnread
                                        ? FontWeight.w500
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (_hasUnread) ...[
                    const SizedBox(width: BrandTokens.space8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: BrandTokens.action,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const SizedBox(width: 8, height: 8),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }
}
