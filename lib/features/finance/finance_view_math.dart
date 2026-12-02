import 'package:flutter/material.dart';

import '../../data/api/app_api_client.dart';
import '../../models/models.dart';
import '../../theme/brand_tokens.dart';

/// Pure presentation helpers for Stage 4 finance UI.
///
/// Saldo (signed balance) rules mirror [FinanceProvider]:
/// - counts toward saldo: only [ExpenseStatus.accepted]
/// - effect = [Expense.amount] × [Expense.splitRatio] (share of the other parent)
/// - viewer paid → `+share`; other paid → `-share`; round per expense
/// - settled / pending / disputed do **not** count toward saldo
/// - pending + disputed: [pendingAcceptanceShareTotal] (outside saldo)
///
/// „Kto zapłacił” month charts still use [countsTowardPaidBalance]
/// (accepted ∪ settled, full amount).
///
/// Multi-child (`Expense.childIds`, no separate ExpenseChild type):
/// - empty or more than one id → bucket [kAllChildrenBucketId] ("Wszystkie")
/// - exactly one id → that child
/// - never double-count the same expense across several child dots

const String kAllChildrenBucketId = '__all_children__';

/// Round half-away from zero to grosze (0.01 PLN).
double roundToGrosze(double value) {
  if (value.isNaN || value.isInfinite) return 0;
  return (value * 100).round() / 100;
}

/// Accepted ∪ settled — for who-paid charts (money that actually moved).
bool countsTowardPaidBalance(ExpenseStatus status) {
  return status == ExpenseStatus.accepted || status == ExpenseStatus.settled;
}

/// Only accepted expenses enter signed saldo.
bool countsTowardSaldo(ExpenseStatus status) {
  return status == ExpenseStatus.accepted;
}

/// Display labels (Stage 4 UI). Model [Expense.statusLabel] stays unchanged.
String financeStatusDisplayLabel(ExpenseStatus status) {
  switch (status) {
    case ExpenseStatus.pending:
      return 'Do akceptacji';
    case ExpenseStatus.accepted:
      return 'Zaakceptowany';
    case ExpenseStatus.disputed:
      return 'Sporny';
    case ExpenseStatus.settled:
      return 'Oddane';
  }
}

/// Other parent's share for one expense (grosze).
double otherParentShare(Expense expense) =>
    roundToGrosze(expense.amount * expense.splitRatio);

/// Signed effect of one expense on the viewer's saldo.
///
/// `splitRatio` = share of the **other** parent. Viewer paid → `+share`;
/// other paid → `-share`. [countsTowardBalance] only for accepted.
({double signedAmount, bool countsTowardBalance}) rowBalanceEffect({
  required Expense expense,
  required String viewerId,
}) {
  final counts = countsTowardSaldo(expense.status);
  final share = otherParentShare(expense);
  final signed =
      expense.paidBy.trim() == viewerId.trim() ? share : -share;
  return (signedAmount: share == 0 ? 0.0 : signed, countsTowardBalance: counts);
}

/// Sum of row effects that count toward saldo — must equal
/// [FinanceProvider.signedBalanceForUser] for the same expense set.
double sumCountingRowEffects({
  required List<Expense> expenses,
  required String viewerId,
  String? currency,
}) {
  var sum = 0.0;
  for (final expense in expenses) {
    if (currency != null &&
        expense.currency.trim().toUpperCase() != currency.trim().toUpperCase()) {
      continue;
    }
    final effect = rowBalanceEffect(expense: expense, viewerId: viewerId);
    if (effect.countsTowardBalance) {
      sum += effect.signedAmount;
    }
  }
  return roundToGrosze(sum);
}

/// Pending + disputed share totals (outside saldo), optionally per currency.
double pendingAcceptanceShareTotal({
  required List<Expense> expenses,
  String? currency,
}) {
  var sum = 0.0;
  for (final expense in expenses) {
    if (expense.status != ExpenseStatus.pending &&
        expense.status != ExpenseStatus.disputed) {
      continue;
    }
    if (currency != null &&
        expense.currency.trim().toUpperCase() != currency.trim().toUpperCase()) {
      continue;
    }
    sum += otherParentShare(expense);
  }
  return roundToGrosze(sum);
}

/// Positive signed → other owes viewer; negative → viewer owes other; ~0 settled.
String balanceSentence({
  required double signedBalance,
  required String otherFirstName,
}) {
  final name = otherFirstName.trim().isEmpty ? 'drugi rodzic' : otherFirstName.trim();
  if (signedBalance.abs() < 0.01) {
    return 'Jesteście rozliczeni';
  }
  if (signedBalance > 0) {
    return '$name ma Ci oddać';
  }
  return 'Masz oddać $name';
}

DateTime? earliestAcceptedUnsettledDate(List<Expense> expenses) {
  DateTime? earliest;
  for (final e in expenses) {
    if (e.status != ExpenseStatus.accepted) continue;
    if (earliest == null || e.date.isBefore(earliest)) {
      earliest = e.date;
    }
  }
  return earliest;
}

List<Expense> expensesInMonth(
  List<Expense> expenses,
  DateTime month, {
  bool onlyCountingStatuses = false,
}) {
  return expenses.where((e) {
    if (e.date.year != month.year || e.date.month != month.month) {
      return false;
    }
    if (onlyCountingStatuses && !countsTowardPaidBalance(e.status)) {
      return false;
    }
    return true;
  }).toList();
}

double monthTotalAmount(List<Expense> monthCountingExpenses) {
  var total = 0.0;
  for (final e in monthCountingExpenses) {
    total += e.amount;
  }
  return roundToGrosze(total);
}

({double paidByA, double paidByB}) whoPaidSplit({
  required List<Expense> monthCountingExpenses,
  required String parentAId,
  required String parentBId,
}) {
  final idA = parentAId.trim();
  final idB = parentBId.trim();
  var a = 0.0;
  var b = 0.0;
  for (final e in monthCountingExpenses) {
    final payer = e.paidBy.trim();
    if (payer == idA) {
      a += e.amount;
    } else if (payer == idB) {
      b += e.amount;
    }
  }
  return (paidByA: roundToGrosze(a), paidByB: roundToGrosze(b));
}

/// Child bucket totals. See file header for multi-child rule.
Map<String, double> perChildTotals({
  required List<Expense> monthCountingExpenses,
}) {
  final Map<String, double> totals = {};
  for (final e in monthCountingExpenses) {
    final key = e.childIds.length == 1 ? e.childIds.first : kAllChildrenBucketId;
    totals[key] = roundToGrosze((totals[key] ?? 0) + e.amount);
  }
  return totals;
}

class CategoryShare {
  final String category;
  final double amount;
  final double percent;

  const CategoryShare({
    required this.category,
    required this.amount,
    required this.percent,
  });
}

List<CategoryShare> categoryShares(List<Expense> monthCountingExpenses) {
  if (monthCountingExpenses.isEmpty) return const [];
  final Map<String, double> raw = {};
  for (final e in monthCountingExpenses) {
    raw[e.category] = (raw[e.category] ?? 0) + e.amount;
  }
  final total = monthTotalAmount(monthCountingExpenses);
  final entries = raw.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return entries
      .map(
        (e) => CategoryShare(
          category: e.key,
          amount: roundToGrosze(e.value),
          percent: total <= 0 ? 0 : roundToGrosze((e.value / total) * 100),
        ),
      )
      .toList();
}

/// TD6 DATA palette (approved). Name always shown as text next to the colour.
const _userCategoryCycle = <Color>[
  BrandTokens.dataSchool,
  BrandTokens.dataHealth,
  BrandTokens.dataActivity,
  BrandTokens.dataClothes,
  BrandTokens.dataFood,
  BrandTokens.dataHoliday,
];

Color categoryDotColor(String category) {
  switch (category) {
    case 'Szkoła':
      return BrandTokens.dataSchool;
    case 'Zdrowie':
      return BrandTokens.dataHealth;
    case 'Zajęcia':
      return BrandTokens.dataActivity;
    case 'Ubrania':
      return BrandTokens.dataClothes;
    case 'Jedzenie':
      return BrandTokens.dataFood;
    case 'Wakacje':
      return BrandTokens.dataHoliday;
    case 'Inne':
      return BrandTokens.dataOther;
    case 'Transport':
    default:
      final h = category.codeUnits.fold<int>(7, (a, c) => a * 31 + c);
      return _userCategoryCycle[h.abs() % _userCategoryCycle.length];
  }
}

Color childDotColor(String bucketId, int indexAmongNamedChildren) {
  if (bucketId == kAllChildrenBucketId) {
    return BrandTokens.childBoth;
  }
  const cycle = <Color>[
    BrandTokens.childFirst,
    BrandTokens.childSecond,
    BrandTokens.childThird,
    BrandTokens.childFourth,
  ];
  return cycle[indexAmongNamedChildren.abs() % cycle.length];
}

/// True when [color] is the hollow „Inne” DATA token.
bool isDataOtherDot(Color color) => color == BrandTokens.dataOther;

/// True when [color] needs the food brand ring (TD6 / GO T5).
bool isDataFoodDot(Color color) => color == BrandTokens.dataFood;

String formatZloty(
  double amount, {
  bool withCurrency = true,
  String currency = 'PLN',
}) {
  final rounded = roundToGrosze(amount);
  final negative = rounded < 0;
  final abs = rounded.abs();
  final whole = abs.truncate();
  final frac = ((abs - whole) * 100).round().clamp(0, 99);
  final wholeStr = _groupThousands(whole);
  final fracStr = frac.toString().padLeft(2, '0');
  final body = '$wholeStr,$fracStr';
  final signed = negative ? '−$body' : body;
  if (!withCurrency) return signed;
  final code = currency.trim().isEmpty ? 'PLN' : currency.trim().toUpperCase();
  return code == 'PLN' ? '$signed zł' : '$signed $code';
}

String _groupThousands(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    if (i > 0 && fromEnd % 3 == 0) {
      buf.write(' ');
    }
    buf.write(s[i]);
  }
  return buf.toString();
}

const List<String> kMonthNamesLocative = [
  'styczniu',
  'lutym',
  'marcu',
  'kwietniu',
  'maju',
  'czerwcu',
  'lipcu',
  'sierpniu',
  'wrześniu',
  'październiku',
  'listopadzie',
  'grudniu',
];

const List<String> kMonthNamesNominative = [
  'Styczeń',
  'Luty',
  'Marzec',
  'Kwiecień',
  'Maj',
  'Czerwiec',
  'Lipiec',
  'Sierpień',
  'Wrzesień',
  'Październik',
  'Listopad',
  'Grudzień',
];

String monthTitleLocative(DateTime month) =>
    'Wydatki w ${kMonthNamesLocative[month.month - 1]} ${month.year}';

String shortDatePl(DateTime date) {
  const months = [
    'sty',
    'lut',
    'mar',
    'kwi',
    'maj',
    'cze',
    'lip',
    'sie',
    'wrz',
    'paź',
    'lis',
    'gru',
  ];
  return '${date.day} ${months[date.month - 1]}';
}

/// Batch "Rozlicz" is enabled only when online (never queued). Legacy path
/// (flag OFF) stays available offline via the list filter.
bool settleBatchActionEnabled({
  required bool settleBatchEnabled,
  required bool isOnline,
}) {
  return !settleBatchEnabled || isOnline;
}

/// User-facing copy for settle-batch / undo API errors (404/409/410).
String settleBatchErrorMessage(
  Object error,
  List<Expense> expenses, {
  required String Function(Object error, {required String fallback})
      fallbackMapper,
}) {
  if (error is ApiException) {
    if (error.statusCode == 410) {
      return 'Rozliczenie jest ostateczne (minęła 1 godzina).';
    }
    if (error.statusCode == 409) {
      final ids = (error.data?['conflictingIds'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [];
      if (ids.isNotEmpty) {
        final names = ids.map((id) {
          for (final e in expenses) {
            if (e.id == id) return e.title;
          }
          return id;
        }).toList();
        return 'Nie można cofnąć: wydatek ${names.first} został zmieniony';
      }
      return 'Nie można dokończyć rozliczenia — któryś wydatek się zmienił. Odświeżono listę.';
    }
    if (error.statusCode == 404) {
      return 'Rozliczenie zbiorcze jest wyłączone. Użyj oznaczenia pojedynczego wydatku.';
    }
  }
  return fallbackMapper(
    error,
    fallback: 'Nie udało się dokończyć rozliczenia.',
  );
}
