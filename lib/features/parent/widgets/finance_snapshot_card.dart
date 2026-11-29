import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_strings.dart';
import '../../../../models/models.dart';
import '../../../../providers/app_provider.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';

class FinanceSnapshotCard extends StatelessWidget {
  final FinanceProvider finance;
  final AppUser? user;
  final AppUser? parentA;
  final AppUser? parentB;

  const FinanceSnapshotCard({
    super.key,
    required this.finance,
    this.user,
    this.parentA,
    this.parentB,
  });

  @override
  Widget build(BuildContext context) {
    final currencyCode = context.watch<AppProvider>().currencyCode;
    final pending = finance.expenses
        .where((e) => e.status == ExpenseStatus.pending)
        .toList();

    final balanceHeadline = user != null && parentA != null && parentB != null
        ? finance.balanceHeadline(
            parentAId: parentA!.id,
            parentBId: parentB!.id,
            parentAName: parentA!.name,
            parentBName: parentB!.name,
            currencyCode: currencyCode,
          )
        : context.tr('Saldo niedostępne');

    final pendingRefund = user != null
        ? finance.pendingRefundForUser(user!.id)
        : finance.totalPending;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BrandTokens.gutter),
      child: Container(
        padding: const EdgeInsets.all(BrandTokens.space16),
        decoration: const BoxDecoration(
          color: BrandTokens.paper,
          border: Border.fromBorderSide(BrandTokens.hairline),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('Wydatki w tym miesiącu'),
                      style: BrandText.small.copyWith(color: BrandTokens.muted),
                    ),
                    Text(
                      '${finance.totalThisMonth.toStringAsFixed(0)} $currencyCode',
                      style: BrandText.h2.copyWith(
                        color: BrandTokens.olive,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      context.tr('Saldo netto'),
                      style: BrandText.small.copyWith(color: BrandTokens.muted),
                    ),
                    Text(
                      context.tr(balanceHeadline).replaceAll(
                            ' winien ',
                            ' ${context.tr('winien')} ',
                          ),
                      textAlign: TextAlign.right,
                      style: BrandText.bodyStrong.copyWith(
                        color: BrandTokens.warn,
                      ),
                    ),
                    const SizedBox(height: BrandTokens.space4),
                    Text(
                      '${context.tr('Oczekujące')}: ${pendingRefund.toStringAsFixed(0)} $currencyCode',
                      style: BrandText.small.copyWith(color: BrandTokens.muted),
                    ),
                  ],
                ),
              ],
            ),
            if (pending.isNotEmpty) ...[
              const SizedBox(height: BrandTokens.space12),
              const ColoredBox(
                color: BrandTokens.hair,
                child: SizedBox(height: 1, width: double.infinity),
              ),
              const SizedBox(height: BrandTokens.space12),
              ...pending.take(2).map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: BrandTokens.space8),
                  child: Row(
                    children: [
                      Icon(e.categoryIcon, size: 16, color: e.statusColor),
                      const SizedBox(width: BrandTokens.space8),
                      Expanded(
                        child: Text(
                          e.title,
                          style: BrandText.body.copyWith(
                            color: BrandTokens.olive,
                          ),
                        ),
                      ),
                      Text(
                        '${e.amountDue.toStringAsFixed(0)} $currencyCode',
                        style: BrandText.bodyStrong.copyWith(
                          color: BrandTokens.warn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
