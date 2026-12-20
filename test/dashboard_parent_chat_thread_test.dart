import 'package:coparentes/models/models.dart';
import 'package:coparentes/utils/messaging_helpers.dart';
import 'package:flutter_test/flutter_test.dart';

MessageThread _thread({
  required String id,
  required String subject,
  required String category,
  required DateTime lastActivity,
  List<Message> messages = const [],
  bool hasUnread = false,
}) {
  return MessageThread(
    id: id,
    subject: subject,
    category: category,
    messages: messages,
    lastActivity: lastActivity,
    hasUnread: hasUnread,
  );
}

Message _message({
  required String id,
  required String threadId,
  required String senderId,
  required DateTime sentAt,
  bool isRead = false,
}) {
  return Message(
    id: id,
    threadId: threadId,
    senderId: senderId,
    senderName: senderId,
    content: id,
    tone: MessageTone.neutral,
    attachments: const [],
    sentAt: sentAt,
    isRead: isRead,
    hash: id,
  );
}

void main() {
  final now = DateTime(2026, 8, 10, 12);

  test('opens the unread conversation instead of the newer empty inbox', () {
    final inbox = _thread(
      id: 'thread_demo_all',
      subject: 'Wszystkie',
      category: 'Wszystkie',
      lastActivity: now.subtract(const Duration(minutes: 30)),
    );
    final unread = _thread(
      id: 'thread_demo_001',
      subject: 'Angielski – zmiana terminu',
      category: 'Szkoła',
      lastActivity: now.subtract(const Duration(hours: 2)),
      hasUnread: true,
      messages: [
        _message(
          id: 'msg_demo_001',
          threadId: 'thread_demo_001',
          senderId: 'user_demo_parent_b',
          sentAt: now.subtract(const Duration(hours: 2)),
        ),
      ],
    );

    expect(
      dashboardParentChatThreadId(
        parentThreads: [inbox, unread],
        viewerUserId: 'user_demo_parent_a',
      ),
      'thread_demo_001',
    );
  });

  test('without unread, skips the empty inbox and opens the latest conversation',
      () {
    final inbox = _thread(
      id: 'thread_demo_all',
      subject: 'Wszystkie',
      category: 'Wszystkie',
      lastActivity: now.subtract(const Duration(minutes: 30)),
    );
    final conversation = _thread(
      id: 'thread_demo_002',
      subject: 'Wizyta u dentysty – Zosia',
      category: 'Zdrowie',
      lastActivity: now.subtract(const Duration(days: 1)),
      messages: [
        _message(
          id: 'msg_demo_002',
          threadId: 'thread_demo_002',
          senderId: 'user_demo_parent_a',
          sentAt: now.subtract(const Duration(days: 1)),
          isRead: true,
        ),
      ],
    );

    expect(
      dashboardParentChatThreadId(
        parentThreads: [inbox, conversation],
        viewerUserId: 'user_demo_parent_a',
      ),
      'thread_demo_002',
    );
  });

  test('falls back to the inbox only when it is the only parent thread', () {
    final inbox = _thread(
      id: 'thread_demo_all',
      subject: 'Wszystkie',
      category: 'Wszystkie',
      lastActivity: now,
    );

    expect(
      dashboardParentChatThreadId(
        parentThreads: [inbox],
        viewerUserId: 'user_demo_parent_a',
      ),
      'thread_demo_all',
    );
  });

  test('returns null when there are no parent threads', () {
    expect(
      dashboardParentChatThreadId(
        parentThreads: const [],
        viewerUserId: 'user_demo_parent_a',
      ),
      isNull,
    );
  });
}
