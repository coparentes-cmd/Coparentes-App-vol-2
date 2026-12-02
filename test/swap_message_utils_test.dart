import 'package:coparentes/models/models.dart';
import 'package:coparentes/utils/swap_message_utils.dart';
import 'package:flutter_test/flutter_test.dart';

SwapRequest _swap({
  required String id,
  required String requesterId,
  required DateTime original,
  required DateTime proposed,
  required DateTime createdAt,
  SwapStatus status = SwapStatus.pending,
}) {
  return SwapRequest(
    id: id,
    requesterId: requesterId,
    requesterName: 'Ada',
    originalDate: original,
    proposedDate: proposed,
    status: status,
    createdAt: createdAt,
  );
}

CustodyException _exception({
  required String id,
  required String requesterId,
  required DateTime from,
  required DateTime to,
  required DateTime createdAt,
  CustodyExceptionStatus status = CustodyExceptionStatus.pending,
}) {
  return CustodyException(
    id: id,
    fromDate: from,
    toDate: to,
    custodian: UserRole.parentA,
    exceptionType: CustodyExceptionType.singleDay,
    status: status,
    requesterId: requesterId,
    createdAt: createdAt,
  );
}

Message _message({
  required String id,
  required String senderId,
  required String content,
  required DateTime sentAt,
}) {
  return Message(
    id: id,
    threadId: 't1',
    senderId: senderId,
    senderName: 'Ada',
    content: content,
    tone: MessageTone.neutral,
    attachments: const [],
    sentAt: sentAt,
    isDelivered: true,
    isRead: true,
    hash: 'h-$id',
    messageType: 'system',
  );
}

void main() {
  final dayA = DateTime(2026, 3, 10);
  final dayB = DateTime(2026, 3, 17);
  final dayC = DateTime(2026, 4, 1);
  final dayD = DateTime(2026, 4, 8);

  group('findPendingSwapForMessage', () {
    test('exact date match returns that pending swap', () {
      final older = _swap(
        id: 's-old',
        requesterId: 'p1',
        original: dayA,
        proposed: dayB,
        createdAt: DateTime(2026, 1, 1),
      );
      final newer = _swap(
        id: 's-new',
        requesterId: 'p1',
        original: dayC,
        proposed: dayD,
        createdAt: DateTime(2026, 2, 1),
      );
      final content = [
        swapRequestMessageHeader,
        '',
        'Oryginalny dzień: 10.03.2026',
        'Proponowany dzień: 17.03.2026',
      ].join('\n');

      final found = findPendingSwapForMessage(
        messageContent: content,
        messageSenderId: 'p1',
        swaps: [older, newer],
      );

      expect(found?.id, 's-old');
    });

    test('old message with dates that do not match returns null (no fallback)',
        () {
      final pending = _swap(
        id: 's-new',
        requesterId: 'p1',
        original: dayC,
        proposed: dayD,
        createdAt: DateTime(2026, 2, 1),
      );
      final oldContent = [
        swapRequestMessageHeader,
        '',
        'Oryginalny dzień: 10.03.2026',
        'Proponowany dzień: 17.03.2026',
      ].join('\n');

      final found = findPendingSwapForMessage(
        messageContent: oldContent,
        messageSenderId: 'p1',
        swaps: [pending],
      );

      expect(found, isNull);
    });

    test('message without dates falls back to newest pending of sender', () {
      final older = _swap(
        id: 's-old',
        requesterId: 'p1',
        original: dayA,
        proposed: dayB,
        createdAt: DateTime(2026, 1, 1),
      );
      final newer = _swap(
        id: 's-new',
        requesterId: 'p1',
        original: dayC,
        proposed: dayD,
        createdAt: DateTime(2026, 2, 1),
      );

      final found = findPendingSwapForMessage(
        messageContent: swapRequestMessageHeader,
        messageSenderId: 'p1',
        swaps: [older, newer],
      );

      expect(found?.id, 's-new');
    });
  });

  group('findPendingExceptionForMessage', () {
    test('exact Okres start match returns that pending exception', () {
      final older = _exception(
        id: 'e-old',
        requesterId: 'p1',
        from: dayA,
        to: dayB,
        createdAt: DateTime(2026, 1, 1),
      );
      final newer = _exception(
        id: 'e-new',
        requesterId: 'p1',
        from: dayC,
        to: dayD,
        createdAt: DateTime(2026, 2, 1),
      );
      final content = [
        exceptionRequestMessageHeader,
        '',
        'Okres: 10.03.2026 – 17.03.2026',
      ].join('\n');

      final found = findPendingExceptionForMessage(
        messageContent: content,
        messageSenderId: 'p1',
        exceptions: [older, newer],
      );

      expect(found?.id, 'e-old');
    });

    test('Okres present but no match returns null (no fallback)', () {
      final pending = _exception(
        id: 'e-new',
        requesterId: 'p1',
        from: dayC,
        to: dayD,
        createdAt: DateTime(2026, 2, 1),
      );
      final content = [
        exceptionRequestMessageHeader,
        '',
        'Okres: 10.03.2026 – 17.03.2026',
      ].join('\n');

      final found = findPendingExceptionForMessage(
        messageContent: content,
        messageSenderId: 'p1',
        exceptions: [pending],
      );

      expect(found, isNull);
    });

    test('no Okres falls back to newest pending of sender', () {
      final older = _exception(
        id: 'e-old',
        requesterId: 'p1',
        from: dayA,
        to: dayB,
        createdAt: DateTime(2026, 1, 1),
      );
      final newer = _exception(
        id: 'e-new',
        requesterId: 'p1',
        from: dayC,
        to: dayD,
        createdAt: DateTime(2026, 2, 1),
      );

      final found = findPendingExceptionForMessage(
        messageContent: exceptionRequestMessageHeader,
        messageSenderId: 'p1',
        exceptions: [older, newer],
      );

      expect(found?.id, 'e-new');
    });
  });

  group('findPendingScheduleForMessage', () {
    test('buttons only on newest proposal message of proposer', () {
      final schedule = CustodySchedule(
        id: 'sch1',
        patternType: CustodySchedulePattern.weekAlternating,
        startDate: dayA,
        weekA: const CustodyWeekPattern({}),
        weekB: const CustodyWeekPattern({}),
        status: CustodyScheduleStatus.pendingApproval,
        proposedById: 'p1',
        createdAt: DateTime(2026, 1, 1),
      );
      final olderMsg = _message(
        id: 'm1',
        senderId: 'p1',
        content: scheduleProposalMessageHeader,
        sentAt: DateTime(2026, 1, 1, 10),
      );
      final newerMsg = _message(
        id: 'm2',
        senderId: 'p1',
        content: '$scheduleProposalMessageHeader\n\nod 10.03.2026',
        sentAt: DateTime(2026, 1, 2, 10),
      );
      final thread = [olderMsg, newerMsg];

      expect(
        findPendingScheduleForMessage(
          messageContent: olderMsg.content,
          messageSenderId: 'p1',
          schedule: schedule,
          messageSentAt: olderMsg.sentAt,
          threadMessages: thread,
        ),
        isNull,
      );
      expect(
        findPendingScheduleForMessage(
          messageContent: newerMsg.content,
          messageSenderId: 'p1',
          schedule: schedule,
          messageSentAt: newerMsg.sentAt,
          threadMessages: thread,
        )?.id,
        'sch1',
      );
    });
  });
}
