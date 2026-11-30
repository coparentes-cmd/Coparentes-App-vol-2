import 'package:coparentes/features/finance/finance_view_math.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('EventType colours: handover brand, others muted', () {
    final handover = CalendarEvent(
      id: '1',
      title: 'H',
      startDate: DateTime(2026, 1, 1),
      type: EventType.handover,
      createdBy: 'a',
    );
    final school = CalendarEvent(
      id: '2',
      title: 'S',
      startDate: DateTime(2026, 1, 1),
      type: EventType.school,
      createdBy: 'a',
    );
    expect(handover.typeColor, BrandTokens.brand);
    expect(school.typeColor, BrandTokens.muted);
  });

  test('SwapStatus: pending+counterProposed warn; accepted success; rejected error',
      () {
    SwapRequest swap(SwapStatus s) => SwapRequest(
          id: '1',
          requesterId: 'a',
          requesterName: 'A',
          originalDate: DateTime(2026, 1, 1),
          proposedDate: DateTime(2026, 1, 2),
          status: s,
          createdAt: DateTime(2026, 1, 1),
        );
    expect(swap(SwapStatus.pending).statusColor, BrandTokens.warn);
    expect(swap(SwapStatus.counterProposed).statusColor, BrandTokens.warn);
    expect(swap(SwapStatus.accepted).statusColor, BrandTokens.success);
    expect(swap(SwapStatus.rejected).statusColor, BrandTokens.error);
  });

  test('ExpenseStatus: disputed matches pending warn; accepted brand', () {
    Expense e(ExpenseStatus s) => Expense(
          id: '1',
          title: 't',
          amount: 10,
          currency: 'PLN',
          category: 'Inne',
          childIds: const [],
          paidBy: 'a',
          splitRatio: 0.5,
          date: DateTime(2026, 1, 1),
          status: s,
          hash: 'h',
        );
    expect(e(ExpenseStatus.pending).statusColor, BrandTokens.warn);
    expect(e(ExpenseStatus.disputed).statusColor, BrandTokens.warn);
    expect(e(ExpenseStatus.accepted).statusColor, BrandTokens.brand);
    expect(e(ExpenseStatus.settled).statusColor, BrandTokens.muted);
  });

  test('DATA category + child dots', () {
    expect(categoryDotColor('Szkoła'), BrandTokens.dataSchool);
    expect(categoryDotColor('Jedzenie'), BrandTokens.dataFood);
    expect(categoryDotColor('Inne'), BrandTokens.dataOther);
    expect(isDataFoodDot(categoryDotColor('Jedzenie')), isTrue);
    expect(isDataOtherDot(categoryDotColor('Inne')), isTrue);
    expect(childDotColor(kAllChildrenBucketId, 0), BrandTokens.childBoth);
    expect(childDotColor('c1', 0), BrandTokens.childFirst);
    expect(childDotColor('c2', 1), BrandTokens.childSecond);
  });
}
