import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../finance_view_math.dart';

class SplitOverviewCard extends StatelessWidget {
  final FinanceProvider finance;

  const SplitOverviewCard({super.key, required this.finance});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final members = appProvider.currentWorkspace?.members ?? [];

    AppUser? parentA;
    AppUser? parentB;
    for (final member in members) {
      if (member.role == UserRole.parentA) {
        parentA = member;
      } else if (member.role == UserRole.parentB) {
        parentB = member;
      }
    }

    final a = parentA;
    final b = parentB;
    final totals = a != null && b != null
        ? finance.paidTotalsForParents(
            parentAId: a.id,
            parentBId: b.id,
          )
        : (paidByA: 0.0, paidByB: 0.0);
    final totalA = totals.paidByA;
    final totalB = totals.paidByB;
    final nameA = parentA?.name.split(' ').first ?? 'Rodzic A';
    final nameB = parentB?.name.split(' ').first ?? 'Rodzic B';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$nameA · ${formatZloty(totalA)}',
              style: BrandText.small.copyWith(color: BrandTokens.parentA),
            ),
            Text(
              '$nameB · ${formatZloty(totalB)}',
              style: BrandText.small.copyWith(color: BrandTokens.parentB),
            ),
          ],
        ),
        const SizedBox(height: BrandTokens.space8),
        SizedBox(
          height: 3,
          child: Row(
            children: [
              Expanded(
                flex: (totalA * 1000).round().clamp(1, 100000),
                child: const ColoredBox(color: BrandTokens.parentA),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: (totalB * 1000).round().clamp(1, 100000),
                child: const ColoredBox(color: BrandTokens.parentB),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
