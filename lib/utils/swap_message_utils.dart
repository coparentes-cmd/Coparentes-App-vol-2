import '../config/messaging_categories.dart';
import '../models/models.dart';
import 'calendar_date_utils.dart';

const swapRequestMessageHeader = 'Wniosek o zamianę dnia opieki';
const scheduleProposalMessageHeader = 'Propozycja grafiku opieki';
const exceptionRequestMessageHeader = 'Wniosek o zmianę opiekuna';

bool isSwapScheduleThread(String? category) => category == scheduleCategoryChannel;

bool isSwapRequestMessage(String content) {
  return content.trim().startsWith(swapRequestMessageHeader);
}

bool isScheduleProposalMessage(String content) {
  return content.trim().startsWith(scheduleProposalMessageHeader);
}

bool isExceptionRequestMessage(String content) {
  return content.trim().startsWith(exceptionRequestMessageHeader);
}

DateTime? parsePlDateFromText(String text) {
  final match = RegExp(r'(\d{2})\.(\d{2})\.(\d{4})').firstMatch(text);
  if (match == null) {
    return null;
  }
  return DateTime(
    int.parse(match.group(3)!),
    int.parse(match.group(2)!),
    int.parse(match.group(1)!),
  );
}

DateTime? _parseExceptionRangeStart(String content) {
  for (final line in content.split('\n')) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('Okres:')) {
      continue;
    }
    final value = trimmed.substring('Okres:'.length).trim();
    final parts = value.split('–').map((part) => part.trim()).toList();
    return parsePlDateFromText(parts.first);
  }
  return null;
}

SwapRequest? findPendingSwapForMessage({
  required String messageContent,
  required String messageSenderId,
  required List<SwapRequest> swaps,
}) {
  if (!isSwapRequestMessage(messageContent)) {
    return null;
  }

  DateTime? original;
  DateTime? proposed;
  for (final line in messageContent.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.startsWith('Oryginalny dzień:')) {
      original = parsePlDateFromText(trimmed);
    } else if (trimmed.startsWith('Proponowany dzień:')) {
      proposed = parsePlDateFromText(trimmed);
    }
  }

  final pending = swaps
      .where(
        (swap) =>
            swap.status == SwapStatus.pending &&
            swap.requesterId == messageSenderId,
      )
      .toList();

  if (pending.isEmpty) {
    return null;
  }

  final hasDates = original != null && proposed != null;
  if (hasDates) {
    for (final swap in pending) {
      if (isSameCalendarDay(swap.originalDate, original) &&
          isSameCalendarDay(swap.proposedDate, proposed)) {
        return swap;
      }
    }
    // Dates present but no exact match — do not fall back to newest pending.
    return null;
  }

  // No dates in message body: keep newest-pending fallback.
  pending.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return pending.first;
}

CustodySchedule? findPendingScheduleForMessage({
  required String messageContent,
  required String messageSenderId,
  required CustodySchedule? schedule,
  DateTime? messageSentAt,
  List<Message>? threadMessages,
}) {
  if (!isScheduleProposalMessage(messageContent)) {
    return null;
  }
  if (schedule == null ||
      schedule.status != CustodyScheduleStatus.pendingApproval ||
      schedule.proposedById != messageSenderId) {
    return null;
  }
  // When the thread is known: buttons only on the newest proposal from this
  // proposer. Without threadMessages, keep prior behaviour (callers that only
  // know a single body, e.g. messageHasActionableResponse).
  if (threadMessages != null && messageSentAt != null) {
    Message? newestProposal;
    for (final message in threadMessages) {
      if (message.senderId != messageSenderId) {
        continue;
      }
      if (!isScheduleProposalMessage(message.content)) {
        continue;
      }
      if (newestProposal == null ||
          message.sentAt.isAfter(newestProposal.sentAt)) {
        newestProposal = message;
      }
    }
    if (newestProposal != null &&
        newestProposal.sentAt != messageSentAt) {
      return null;
    }
  }
  return schedule;
}

CustodyException? findPendingExceptionForMessage({
  required String messageContent,
  required String messageSenderId,
  required List<CustodyException> exceptions,
}) {
  if (!isExceptionRequestMessage(messageContent)) {
    return null;
  }

  final rangeStart = _parseExceptionRangeStart(messageContent);
  final pending = exceptions
      .where(
        (item) =>
            item.status == CustodyExceptionStatus.pending &&
            item.requesterId == messageSenderId,
      )
      .toList();

  if (pending.isEmpty) {
    return null;
  }

  if (rangeStart != null) {
    for (final item in pending) {
      if (isSameCalendarDay(item.fromDate, rangeStart)) {
        return item;
      }
    }
    // "Okres:" present but no exact match — do not fall back to newest.
    return null;
  }

  // No period in message body: keep newest-pending fallback.
  pending.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return pending.first;
}

bool canRespondToSwapMessage({
  required SwapRequest swap,
  required String? viewerUserId,
}) {
  if (viewerUserId == null) {
    return false;
  }
  if (viewerUserId == swap.requesterId) {
    return false;
  }
  return swap.status == SwapStatus.pending;
}

bool canRespondToScheduleMessage({
  required CustodySchedule schedule,
  required String? viewerUserId,
}) {
  if (viewerUserId == null || viewerUserId == schedule.proposedById) {
    return false;
  }
  return schedule.status == CustodyScheduleStatus.pendingApproval;
}

bool canRespondToExceptionMessage({
  required CustodyException exception,
  required String? viewerUserId,
}) {
  if (viewerUserId == null || viewerUserId == exception.requesterId) {
    return false;
  }
  return exception.status == CustodyExceptionStatus.pending;
}

bool messageHasActionableResponse({
  required Message message,
  required String? threadCategory,
  required String? viewerUserId,
  required List<SwapRequest> swaps,
  required CustodySchedule? schedule,
  required List<CustodyException> exceptions,
}) {
  if (!isSwapScheduleThread(threadCategory)) {
    return false;
  }

  final swap = findPendingSwapForMessage(
    messageContent: message.content,
    messageSenderId: message.senderId,
    swaps: swaps,
  );
  if (swap != null &&
      canRespondToSwapMessage(swap: swap, viewerUserId: viewerUserId)) {
    return true;
  }

  final pendingSchedule = findPendingScheduleForMessage(
    messageContent: message.content,
    messageSenderId: message.senderId,
    schedule: schedule,
  );
  if (pendingSchedule != null &&
      canRespondToScheduleMessage(
        schedule: pendingSchedule,
        viewerUserId: viewerUserId,
      )) {
    return true;
  }

  final exception = findPendingExceptionForMessage(
    messageContent: message.content,
    messageSenderId: message.senderId,
    exceptions: exceptions,
  );
  return exception != null &&
      canRespondToExceptionMessage(
        exception: exception,
        viewerUserId: viewerUserId,
      );
}

int? lastActionableMessageIndex({
  required List<Message> messages,
  required String? threadCategory,
  required String? viewerUserId,
  required List<SwapRequest> swaps,
  required CustodySchedule? schedule,
  required List<CustodyException> exceptions,
}) {
  for (var index = messages.length - 1; index >= 0; index--) {
    if (messageHasActionableResponse(
      message: messages[index],
      threadCategory: threadCategory,
      viewerUserId: viewerUserId,
      swaps: swaps,
      schedule: schedule,
      exceptions: exceptions,
    )) {
      return index;
    }
  }
  return null;
}
