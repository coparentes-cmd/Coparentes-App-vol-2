import '../../../models/models.dart';

const _polishWeekdaysShort = [
  'poniedziałek',
  'wtorek',
  'środa',
  'czwartek',
  'piątek',
  'sobota',
  'niedziela',
];

/// Genitive after „do …”: do poniedziałku / środy / …
const _polishWeekdaysGenitive = [
  'poniedziałku',
  'wtorku',
  'środy',
  'czwartku',
  'piątku',
  'soboty',
  'niedzieli',
];

const _englishWeekdaysShort = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// First name token, or empty.
String dashboardFirstName(String? fullName) {
  if (fullName == null) return '';
  final trimmed = fullName.trim();
  if (trimmed.isEmpty) return '';
  return trimmed.split(RegExp(r'\s+')).first;
}

/// Single child first name, or `"dzieci"` / `"children"` when more than one.
String dashboardChildSubject(
  List<ChildProfile> children, {
  String languageCode = 'pl',
}) {
  if (children.isEmpty) return '';
  if (children.length > 1) {
    return languageCode == 'en' ? 'children' : 'dzieci';
  }
  return dashboardFirstName(children.first.name);
}

/// Eyebrow date part: `SOBOTA 10.08` (PL) / `SATURDAY 10.08` (EN), uppercased weekday.
String dashboardEyebrowDatePart(DateTime day, {String languageCode = 'pl'}) {
  final english = languageCode == 'en';
  final weekday = english
      ? _englishWeekdaysShort[day.weekday - 1]
      : _polishWeekdaysShort[day.weekday - 1];
  final dd = day.day.toString().padLeft(2, '0');
  final mm = day.month.toString().padLeft(2, '0');
  return '${weekday.toUpperCase()} $dd.$mm';
}

/// Eyebrow only (Teal v7 / T3): `DZIŚ` / `TODAY`. Date lives in the handover line.
String dashboardEyebrowLabel(DateTime day, {String languageCode = 'pl'}) {
  return languageCode == 'en' ? 'TODAY' : 'DZIŚ';
}

String _custodianPlaceWord(UserRole custodian, {String languageCode = 'pl'}) {
  final english = languageCode == 'en';
  if (custodian == UserRole.parentA) {
    return english ? 'mum' : 'mamy';
  }
  return english ? 'dad' : 'taty';
}

String _untilWeekday(DateTime day, {String languageCode = 'pl'}) {
  final english = languageCode == 'en';
  return english
      ? _englishWeekdaysShort[day.weekday - 1]
      : _polishWeekdaysGenitive[day.weekday - 1];
}

/// Serif heading for the Start band.
///
/// Examples (PL):
/// - `dzieci jest z Tobą do poniedziałku 16:00`
/// - `Zosia jest u taty do środy 17:00`
String dashboardCustodyHeading({
  required String childSubject,
  required UserRole? todayCustodian,
  required UserRole? viewerRole,
  required CustodySlot? nextHandover,
  String languageCode = 'pl',
}) {
  if (childSubject.isEmpty || todayCustodian == null) {
    return languageCode == 'en' ? 'No custody data' : 'Brak danych opieki';
  }

  final untilDay = nextHandover?.date;
  final untilTime = nextHandover?.handoverTime?.trim();
  final untilPart = untilDay == null
      ? null
      : [
          _untilWeekday(untilDay, languageCode: languageCode),
          if (untilTime != null && untilTime.isNotEmpty) untilTime,
        ].join(' ');

  final withYou = viewerRole != null && viewerRole == todayCustodian;
  final english = languageCode == 'en';
  final plural = childSubject == 'dzieci' || childSubject == 'children';

  if (withYou) {
    final body = english
        ? (plural
            ? '$childSubject are with you'
            : '$childSubject is with you')
        : (plural
            ? '$childSubject są z Tobą'
            : '$childSubject jest z Tobą');
    if (untilPart == null) return body;
    return english ? '$body until $untilPart' : '$body do $untilPart';
  }

  final place = _custodianPlaceWord(todayCustodian, languageCode: languageCode);
  final body = english
      ? (plural
          ? '$childSubject are at $place'
          : '$childSubject is at $place')
      : (plural
          ? '$childSubject są u $place'
          : '$childSubject jest u $place');
  if (untilPart == null) return body;
  return english ? '$body until $untilPart' : '$body do $untilPart';
}

/// Primary handover line (v7): `Przekazanie · pon. 30.11, 17:00`.
/// Returns null when there is no handover.
String? dashboardHandoverPrimaryLine(
  CustodySlot? handover, {
  String languageCode = 'pl',
}) {
  if (handover == null) return null;
  final english = languageCode == 'en';
  final day = handover.date.toLocal();
  final weekday = english
      ? _englishWeekdaysAbbrev[day.weekday - 1]
      : _polishWeekdaysAbbrev[day.weekday - 1];
  final dd = day.day.toString().padLeft(2, '0');
  final mm = day.month.toString().padLeft(2, '0');
  final time = handover.handoverTime?.trim();
  final when = (time == null || time.isEmpty)
      ? '$weekday $dd.$mm'
      : '$weekday $dd.$mm, $time';
  final label = english ? 'Handover' : 'Przekazanie';
  return '$label · $when';
}

/// Second handover line (v7): `{place} · {who}` from existing slot + name.
/// Omits missing parts; returns null if both missing.
String? dashboardHandoverPlaceWhoLine({
  required CustodySlot? handover,
  required String? whoFirstName,
  String languageCode = 'pl',
}) {
  if (handover == null) return null;
  final place = handover.handoverLocation?.trim();
  final hasPlace = place != null && place.isNotEmpty;
  final name = whoFirstName?.trim() ?? '';
  final who = name.isEmpty
      ? null
      : (languageCode == 'en' ? '$name is bringing' : '$name przywozi');
  if (hasPlace && who != null) return '$place · $who';
  if (hasPlace) return place;
  if (who != null) return who;
  return null;
}

/// Legacy one-line meta (still used where needed).
String dashboardHandoverMetaLine(
  CustodySlot? handover, {
  String languageCode = 'pl',
}) {
  return dashboardHandoverPrimaryLine(handover, languageCode: languageCode) ??
      (languageCode == 'en'
          ? 'No handover planned'
          : 'Brak zaplanowanego przekazania');
}

const _polishWeekdaysAbbrev = [
  'pon.',
  'wt.',
  'śr.',
  'czw.',
  'pt.',
  'sob.',
  'niedz.',
];

const _englishWeekdaysAbbrev = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Polish-style amount for Start meta: `173,75 zł`.
String dashboardPendingAmountLabel(double amount) {
  final fixed = amount.toStringAsFixed(2).replaceAll('.', ',');
  return '$fixed zł';
}

String dashboardUnreadMeta(int unreadCount, {String languageCode = 'pl'}) {
  final english = languageCode == 'en';
  if (unreadCount <= 0) {
    return english ? 'No new messages' : 'Brak nowych wiadomości';
  }
  if (unreadCount == 1) {
    return english ? '1 new message' : '1 nowa wiadomość';
  }
  return english
      ? '$unreadCount new messages'
      : '$unreadCount nowe wiadomości';
}

String dashboardFinanceMeta({
  required int pendingCount,
  required double totalPending,
  String languageCode = 'pl',
}) {
  final amount = dashboardPendingAmountLabel(totalPending);
  final english = languageCode == 'en';
  if (pendingCount <= 0) {
    return english ? 'Nothing pending' : 'Brak do akceptacji';
  }
  if (pendingCount == 1) {
    return english
        ? '1 to accept · $amount'
        : '1 do akceptacji · $amount';
  }
  return english
      ? '$pendingCount to accept · $amount'
      : '$pendingCount do akceptacji · $amount';
}

String dashboardCalendarMeta(
  CalendarEvent? nextEvent, {
  String languageCode = 'pl',
}) {
  if (nextEvent == null) {
    return languageCode == 'en' ? 'No upcoming events' : 'Brak nadchodzących';
  }
  final local = nextEvent.startDate.toLocal();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '${nextEvent.title}, $hh:$mm';
}

bool dashboardHeaderIsParentA(UserRole? custodian) {
  return custodian == UserRole.parentA;
}
