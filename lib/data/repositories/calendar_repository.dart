import '../../models/models.dart';
import '../../utils/calendar_date_utils.dart';
import '../api/app_api_client.dart';
import '../local/offline_store.dart';
import '../models/calendar_snapshot.dart';
import '../serializers/calendar_serializers.dart';
import '../serializers/api_serializers.dart' show userRoleToApi;

class CalendarRepository {
  final AppApiClient _apiClient;
  final OfflineStore _offlineStore;

  CalendarRepository({
    required AppApiClient apiClient,
    required OfflineStore offlineStore,
  })  : _apiClient = apiClient,
        _offlineStore = offlineStore;

  Future<CalendarSnapshot> fetchCalendar() async {
    await syncPendingActions();

    try {
      final payload = await _apiClient.getJson('/calendar');
      final snapshot = _snapshotFromPayload(payload);
      await _saveSnapshot(snapshot);
      return snapshot;
    } catch (error) {
      final cached = _getCachedSnapshot();
      if (!cached.isEmpty) {
        return cached;
      }
      rethrow;
    }
  }

  Future<CalendarEvent> createEvent({
    required String title,
    required DateTime startDate,
    required EventType type,
    String? description,
    DateTime? endDate,
    String? childId,
    String? location,
  }) async {
    try {
      final payload = await _apiClient.postJson('/calendar/events', {
        'title': title,
        'startDate': calendarStartDateToApiIso(startDate),
        'type': eventTypeToApi(type),
        if (description != null) 'description': description,
        if (endDate != null) 'endDate': calendarStartDateToApiIso(endDate),
        if (childId != null) 'childId': childId,
        if (location != null) 'location': location,
      });
      final event = calendarEventFromJson(payload);
      try {
        await _upsertEventInCache(event);
      } catch (_) {
        // Event already saved on the server — keep the success path.
      }
      return event;
    } catch (error) {
      if (!_apiClient.isNetworkError(error)) {
        rethrow;
      }

      final now = DateTime.now();
      final local = CalendarEvent(
        id: 'local_evt_${now.microsecondsSinceEpoch}',
        title: title,
        description: description,
        startDate: startDate,
        endDate: endDate,
        type: type,
        childId: childId,
        createdBy: 'pending',
        location: location,
      );
      await _upsertEventInCache(local);
      await _offlineStore.appendPendingAction({
        'type': 'calendar.createEvent',
        'createdAt': now.toIso8601String(),
        'payload': {
          'clientEventId': local.id,
          'title': title,
          'description': description,
          'startDate': calendarStartDateToApiIso(startDate),
          'endDate': endDate != null ? calendarStartDateToApiIso(endDate) : null,
          'type': eventTypeToApi(type),
          'childId': childId,
          'location': location,
        },
      });
      return local;
    }
  }

  Future<CalendarEvent> deleteEvent(String eventId) async {
    final payload = await _apiClient.deleteJson('/calendar/events/$eventId');
    final event = calendarEventFromJson(payload);
    try {
      await _upsertEventInCache(event);
    } catch (_) {
      // Soft-deleted on the server — keep the success path.
    }
    return event;
  }

  Future<CalendarEvent> updateEvent({
    required String id,
    required String title,
    required DateTime startDate,
    required EventType type,
    String? description,
    DateTime? endDate,
    String? childId,
    String? location,
  }) async {
    try {
      final payload = await _apiClient.patchJson('/calendar/events/$id', {
        'title': title,
        'startDate': calendarStartDateToApiIso(startDate),
        'type': eventTypeToApi(type),
        if (description != null) 'description': description,
        if (endDate != null) 'endDate': calendarStartDateToApiIso(endDate),
        // Always send (including null) so clearing child = "all children" persists.
        'childId': childId,
        if (location != null) 'location': location,
      });
      final event = calendarEventFromJson(payload);
      await _upsertEventInCache(event);
      return event;
    } catch (error) {
      if (!_apiClient.isNetworkError(error)) {
        rethrow;
      }

      final snapshot = _getCachedSnapshot();
      final index = snapshot.events.indexWhere((event) => event.id == id);
      if (index < 0) {
        rethrow;
      }

      final existing = snapshot.events[index];
      final local = CalendarEvent(
        id: id,
        title: title,
        description: description ?? existing.description,
        startDate: startDate,
        endDate: endDate ?? existing.endDate,
        type: type,
        childId: childId,
        createdBy: existing.createdBy,
        location: location ?? existing.location,
        deletedAt: existing.deletedAt,
      );
      await _upsertEventInCache(local);
      await _offlineStore.appendPendingAction({
        'type': 'calendar.updateEvent',
        'createdAt': DateTime.now().toIso8601String(),
        'payload': {
          'eventId': id,
          'title': title,
          'startDate': calendarStartDateToApiIso(startDate),
          'type': eventTypeToApi(type),
          if (description != null) 'description': description,
          if (endDate != null) 'endDate': calendarStartDateToApiIso(endDate),
          'childId': childId,
          if (location != null) 'location': location,
        },
      });
      return local;
    }
  }

  Future<SwapRequest> createSwapRequest({
    required DateTime originalDate,
    required DateTime proposedDate,
    String? reason,
  }) async {
    try {
      final payload = await _apiClient.postJson('/calendar/swaps', {
        'originalDate': calendarDateToApiIso(originalDate),
        'proposedDate': calendarDateToApiIso(proposedDate),
        if (reason != null) 'reason': reason,
      });
      final swap = swapRequestFromJson(payload);
      await _upsertSwapInCache(swap);
      return swap;
    } catch (error) {
      if (!_apiClient.isNetworkError(error)) {
        rethrow;
      }

      final now = DateTime.now();
      final local = SwapRequest(
        id: 'local_swap_${now.microsecondsSinceEpoch}',
        requesterId: 'pending',
        requesterName: 'Ja',
        originalDate: originalDate,
        proposedDate: proposedDate,
        reason: reason,
        status: SwapStatus.pending,
        createdAt: now,
      );
      await _upsertSwapInCache(local);
      await _offlineStore.appendPendingAction({
        'type': 'calendar.createSwap',
        'createdAt': now.toIso8601String(),
        'payload': {
          'clientSwapId': local.id,
          'originalDate': calendarDateToApiIso(originalDate),
          'proposedDate': calendarDateToApiIso(proposedDate),
          'reason': reason,
        },
      });
      return local;
    }
  }

  Future<SwapRequest> respondToSwap({
    required String swapId,
    required SwapStatus status,
    String? responseNote,
  }) async {
    try {
      final payload = await _apiClient.postJson('/calendar/swaps/$swapId/respond', {
        'status': swapStatusToApi(status),
        if (responseNote != null) 'responseNote': responseNote,
      });
      final swap = swapRequestFromJson(payload);
      await _upsertSwapInCache(swap);
      return swap;
    } catch (error) {
      if (!_apiClient.isNetworkError(error)) {
        rethrow;
      }

      final cached = _getCachedSnapshot();
      final index = cached.swapRequests.indexWhere((s) => s.id == swapId);
      if (index < 0) {
        rethrow;
      }

      final existing = cached.swapRequests[index];
      final optimistic = SwapRequest(
        id: existing.id,
        requesterId: existing.requesterId,
        requesterName: existing.requesterName,
        originalDate: existing.originalDate,
        proposedDate: existing.proposedDate,
        reason: existing.reason,
        status: status,
        createdAt: existing.createdAt,
        responseNote: responseNote,
      );
      cached.swapRequests[index] = optimistic;
      await _saveSnapshot(cached);

      await _offlineStore.appendPendingAction({
        'type': 'calendar.respondToSwap',
        'createdAt': DateTime.now().toIso8601String(),
        'payload': {
          'swapId': swapId,
          'status': swapStatusToApi(status),
          'responseNote': responseNote,
        },
      });
      return optimistic;
    }
  }

  Future<void> syncPendingActions() async {
    final actions = _offlineStore.getPendingActions();
    if (actions.isEmpty) {
      return;
    }

    var snapshot = _getCachedSnapshot();
    final rewrittenQueue = <Map<String, dynamic>>[];
    var networkFailed = false;

    for (final action in actions) {
      final type = action['type'] as String? ?? '';
      if (!type.startsWith('calendar.')) {
        rewrittenQueue.add(action);
        continue;
      }

      if (networkFailed) {
        rewrittenQueue.add(action);
        continue;
      }

      try {
        switch (type) {
          case 'calendar.createEvent':
            final payload = Map<String, dynamic>.from(action['payload'] as Map);
            final response = await _apiClient.postJson('/calendar/events', {
              'title': payload['title'],
              'startDate': _normalizeApiDateString(payload['startDate'] as String),
              'type': payload['type'],
              if (payload['description'] != null) 'description': payload['description'],
              if (payload['endDate'] != null)
                'endDate': _normalizeApiDateString(payload['endDate'] as String),
              if (payload['childId'] != null) 'childId': payload['childId'],
              if (payload['location'] != null) 'location': payload['location'],
            });
            final event = calendarEventFromJson(response);
            final clientId = payload['clientEventId'] as String;
            _replaceEventId(snapshot, clientId, event);
            break;
          case 'calendar.updateEvent':
            final payload = Map<String, dynamic>.from(action['payload'] as Map);
            final eventId = payload['eventId'] as String;
            final response = await _apiClient.patchJson('/calendar/events/$eventId', {
              'title': payload['title'],
              'startDate': _normalizeApiDateString(payload['startDate'] as String),
              'type': payload['type'],
              if (payload['description'] != null) 'description': payload['description'],
              if (payload['endDate'] != null)
                'endDate': _normalizeApiDateString(payload['endDate'] as String),
              'childId': payload['childId'],
              if (payload['location'] != null) 'location': payload['location'],
            });
            final event = calendarEventFromJson(response);
            _replaceEventId(snapshot, eventId, event);
            break;
          case 'calendar.createSwap':
            final payload = Map<String, dynamic>.from(action['payload'] as Map);
            final response = await _apiClient.postJson('/calendar/swaps', {
              'originalDate':
                  _normalizeApiDateString(payload['originalDate'] as String),
              'proposedDate':
                  _normalizeApiDateString(payload['proposedDate'] as String),
              if (payload['reason'] != null) 'reason': payload['reason'],
            });
            final swap = swapRequestFromJson(response);
            final clientId = payload['clientSwapId'] as String;
            _replaceSwapId(snapshot, clientId, swap);
            break;
          case 'calendar.respondToSwap':
            final payload = Map<String, dynamic>.from(action['payload'] as Map);
            final response = await _apiClient.postJson(
              '/calendar/swaps/${payload['swapId']}/respond',
              {
                'status': payload['status'],
                if (payload['responseNote'] != null)
                  'responseNote': payload['responseNote'],
              },
            );
            final swap = swapRequestFromJson(response);
            final index =
                snapshot.swapRequests.indexWhere((s) => s.id == swap.id);
            if (index >= 0) {
              snapshot.swapRequests[index] = swap;
            }
            break;
          default:
            rewrittenQueue.add(action);
        }
      } on ApiException catch (error) {
        if (error.statusCode >= 500) {
          // Keep retrying later — do not block calendar fetch.
          networkFailed = true;
          rewrittenQueue.add(action);
        }
        // 4xx: drop the poisoned action so fetch can proceed.
      } catch (_) {
        networkFailed = true;
        rewrittenQueue.add(action);
      }
    }

    await _saveSnapshot(snapshot);
    await _offlineStore.savePendingActions(rewrittenQueue);
  }

  CalendarSnapshot _snapshotFromPayload(Map<String, dynamic> payload) {
    final slots = (payload['custodySlots'] as List<dynamic>? ?? [])
        .map((item) => custodySlotFromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    final events = (payload['events'] as List<dynamic>? ?? [])
        .map((item) => calendarEventFromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    final swaps = (payload['swapRequests'] as List<dynamic>? ?? [])
        .map((item) => swapRequestFromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    final schedule = custodyScheduleFromJson(
      payload['custodySchedule'] as Map<String, dynamic>?,
    );
    final exceptions = (payload['custodyExceptions'] as List<dynamic>? ?? [])
        .map((item) => custodyExceptionFromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    return CalendarSnapshot(
      custodySlots: slots,
      events: events,
      swapRequests: swaps,
      custodySchedule: schedule,
      custodyExceptions: exceptions,
    );
  }

  CalendarSnapshot _getCachedSnapshot() {
    final raw = _offlineStore.getCalendarSnapshot();
    if (raw == null) {
      // Growable lists — const [] is immutable and breaks insert/add on web
      // where the calendar cache is intentionally not persisted.
      return CalendarSnapshot(
        custodySlots: <CustodySlot>[],
        events: <CalendarEvent>[],
        swapRequests: <SwapRequest>[],
        custodyExceptions: <CustodyException>[],
      );
    }
    return _snapshotFromPayload(raw);
  }

  Future<void> _saveSnapshot(CalendarSnapshot snapshot) async {
    try {
      await _offlineStore.saveCalendarSnapshot({
        'custodySlots': snapshot.custodySlots.map(custodySlotToJson).toList(),
        'events': snapshot.events.map(calendarEventToJson).toList(),
        'swapRequests': snapshot.swapRequests.map(swapRequestToJson).toList(),
        if (snapshot.custodySchedule != null)
          'custodySchedule': custodyScheduleToJson(snapshot.custodySchedule!),
        'custodyExceptions':
            snapshot.custodyExceptions.map(custodyExceptionToJson).toList(),
      });
    } catch (_) {
      // Cache is best-effort (no-op on web); never fail a successful API write.
    }
  }

  CalendarSnapshot getCachedSnapshot() => _getCachedSnapshot();

  Future<void> persistSnapshot(CalendarSnapshot snapshot) =>
      _saveSnapshot(snapshot);

  Future<CustodySchedule> proposeSchedule({
    required CustodySchedulePattern patternType,
    required DateTime startDate,
    DateTime? endDate,
    CustodyWeekPattern? weekA,
    CustodyWeekPattern? weekB,
    int? weekInterval,
    String? handoverTime,
    String? handoverLocation,
  }) async {
    final payload = await _apiClient.postJson('/calendar/schedules', {
      'patternType': custodySchedulePatternToApi(patternType),
      'startDate': calendarDateToApiIso(startDate),
      if (endDate != null) 'endDate': calendarDateToApiIso(endDate),
      if (weekA != null)
        'weekA': weekPatternToApiWithInterval(
          weekA,
          weekInterval: weekInterval,
        ),
      if (weekB != null) 'weekB': weekPatternToApi(weekB),
      if (weekInterval != null) 'weekInterval': weekInterval,
      if (handoverTime != null) 'handoverTime': handoverTime,
      if (handoverLocation != null) 'handoverLocation': handoverLocation,
    });
    final schedule = custodyScheduleFromJson(payload)!;
    final snapshot = _getCachedSnapshot();
    await _saveSnapshot(
      CalendarSnapshot(
        custodySlots: snapshot.custodySlots,
        events: snapshot.events,
        swapRequests: snapshot.swapRequests,
        custodySchedule: schedule,
        custodyExceptions: snapshot.custodyExceptions,
      ),
    );
    return schedule;
  }

  Future<CustodySchedule> respondToSchedule({
    required String scheduleId,
    required bool approve,
    String? responseNote,
  }) async {
    final payload = await _apiClient.postJson(
      '/calendar/schedules/$scheduleId/respond',
      {
        'approve': approve,
        if (responseNote != null) 'responseNote': responseNote,
      },
    );
    final schedule = custodyScheduleFromJson(payload)!;
    final snapshot = _getCachedSnapshot();
    await _saveSnapshot(
      CalendarSnapshot(
        custodySlots: snapshot.custodySlots,
        events: snapshot.events,
        swapRequests: snapshot.swapRequests,
        custodySchedule: approve ? schedule : null,
        custodyExceptions: snapshot.custodyExceptions,
      ),
    );
    return schedule;
  }

  Future<CustodyException> createException({
    required DateTime fromDate,
    DateTime? toDate,
    required UserRole custodian,
    CustodyExceptionType? exceptionType,
    String? reason,
  }) async {
    final payload = await _apiClient.postJson('/calendar/exceptions', {
      'fromDate': calendarDateToApiIso(fromDate),
      'toDate': calendarDateToApiIso(toDate ?? fromDate),
      'custodian': userRoleToApi(custodian),
      if (exceptionType != null)
        'exceptionType': custodyExceptionTypeToApi(exceptionType),
      if (reason != null) 'reason': reason,
    });
    final exception = custodyExceptionFromJson(payload);
    final snapshot = _getCachedSnapshot();
    final exceptions = List<CustodyException>.from(snapshot.custodyExceptions)
      ..insert(0, exception);
    await _saveSnapshot(
      CalendarSnapshot(
        custodySlots: List<CustodySlot>.from(snapshot.custodySlots),
        events: List<CalendarEvent>.from(snapshot.events),
        swapRequests: List<SwapRequest>.from(snapshot.swapRequests),
        custodySchedule: snapshot.custodySchedule,
        custodyExceptions: exceptions,
      ),
    );
    return exception;
  }

  Future<CustodyException> respondToException({
    required String exceptionId,
    required bool approve,
    String? responseNote,
  }) async {
    final payload = await _apiClient.postJson(
      '/calendar/exceptions/$exceptionId/respond',
      {
        'approve': approve,
        if (responseNote != null) 'responseNote': responseNote,
      },
    );
    return custodyExceptionFromJson(payload);
  }

  Future<CustodySlot> updateSlotHandover({
    required String slotId,
    String? handoverTime,
    String? handoverLocation,
  }) async {
    final payload = await _apiClient.patchJson('/calendar/slots/$slotId', {
      if (handoverTime != null) 'handoverTime': handoverTime,
      if (handoverLocation != null) 'handoverLocation': handoverLocation,
    });
    final slot = custodySlotFromJson(payload);
    final snapshot = _getCachedSnapshot();
    final slots = List<CustodySlot>.from(snapshot.custodySlots);
    final index = slots.indexWhere((item) => item.id == slotId);
    if (index >= 0) {
      slots[index] = slot;
    }
    await _saveSnapshot(
      CalendarSnapshot(
        custodySlots: slots,
        events: List<CalendarEvent>.from(snapshot.events),
        swapRequests: List<SwapRequest>.from(snapshot.swapRequests),
        custodySchedule: snapshot.custodySchedule,
        custodyExceptions:
            List<CustodyException>.from(snapshot.custodyExceptions),
      ),
    );
    return slot;
  }

  Future<void> _upsertSwapInCache(SwapRequest swap) async {
    final snapshot = _getCachedSnapshot();
    final swaps = List<SwapRequest>.from(snapshot.swapRequests);
    final index = swaps.indexWhere((s) => s.id == swap.id);
    if (index >= 0) {
      swaps[index] = swap;
    } else {
      swaps.insert(0, swap);
    }
    await _saveSnapshot(
      CalendarSnapshot(
        custodySlots: List<CustodySlot>.from(snapshot.custodySlots),
        events: List<CalendarEvent>.from(snapshot.events),
        swapRequests: swaps,
        custodySchedule: snapshot.custodySchedule,
        custodyExceptions:
            List<CustodyException>.from(snapshot.custodyExceptions),
      ),
    );
  }

  Future<void> _upsertEventInCache(CalendarEvent event) async {
    final snapshot = _getCachedSnapshot();
    final events = List<CalendarEvent>.from(snapshot.events);
    final index = events.indexWhere((e) => e.id == event.id);
    if (index >= 0) {
      events[index] = event;
    } else {
      events.insert(0, event);
    }
    events.sort((a, b) => a.startDate.compareTo(b.startDate));
    await _saveSnapshot(
      CalendarSnapshot(
        custodySlots: List<CustodySlot>.from(snapshot.custodySlots),
        events: events,
        swapRequests: List<SwapRequest>.from(snapshot.swapRequests),
        custodySchedule: snapshot.custodySchedule,
        custodyExceptions:
            List<CustodyException>.from(snapshot.custodyExceptions),
      ),
    );
  }

  void _replaceEventId(
    CalendarSnapshot snapshot,
    String oldId,
    CalendarEvent replacement,
  ) {
    final index = snapshot.events.indexWhere((e) => e.id == oldId);
    if (index >= 0) {
      snapshot.events[index] = replacement;
    } else {
      snapshot.events.insert(0, replacement);
    }
  }

  void _replaceSwapId(
    CalendarSnapshot snapshot,
    String oldId,
    SwapRequest replacement,
  ) {
    final index = snapshot.swapRequests.indexWhere((s) => s.id == oldId);
    if (index >= 0) {
      snapshot.swapRequests[index] = replacement;
    } else {
      snapshot.swapRequests.insert(0, replacement);
    }
  }

  String _normalizeApiDateString(String value) {
    if (value.endsWith('Z') || value.contains('+')) {
      return value;
    }
    return calendarStartDateToApiIso(DateTime.parse(value));
  }
}
