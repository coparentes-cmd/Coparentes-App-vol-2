import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/providers/finance_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('stage 0c finance baseline (demo seed)', () {
    late FinanceProvider provider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      provider = FinanceProvider(
        repository: FinanceRepository(
          apiClient: AppApiClient(baseUrl: 'http://127.0.0.1:0/api'),
          offlineStore: OfflineStore(preferences: preferences),
        ),
      );
      provider.initializeSampleData();
    });

    test('counts and pending amount stay at baseline values', () {
      expect(provider.acceptedCount, 2);
      expect(provider.pendingCount, 2);
      expect(provider.disputedCount, 1);
      expect(provider.settledCount, 1);
      expect(provider.totalPending, closeTo(173.75, 0.0001));
    });

    test('actionable pending matches Finanse meta for each parent', () {
      // Parent A paid exp_001 (280) — only Parent B can respond.
      // Parent B paid exp_006 (67.50) — only Parent A can respond.
      expect(
        provider.actionablePendingCount('user_demo_parent_a'),
        1,
      );
      expect(
        provider.actionablePendingTotal('user_demo_parent_a'),
        closeTo(33.75, 0.0001),
      );
      expect(
        provider.actionablePendingCount('user_demo_parent_b'),
        1,
      );
      expect(
        provider.actionablePendingTotal('user_demo_parent_b'),
        closeTo(140.0, 0.0001),
      );
    });

    test('paid totals and net balance keep current baseline', () {
      final totals = provider.paidTotalsForParents(
        parentAId: 'user_demo_parent_a',
        parentBId: 'user_demo_parent_b',
      );

      expect(totals.paidByA, closeTo(460.0, 0.0001));
      expect(totals.paidByB, closeTo(180.0, 0.0001));

      final net = provider.netBalanceParentBOwesParentA(
        parentAId: 'user_demo_parent_a',
        parentBId: 'user_demo_parent_b',
      );
      // Phase D: accepted × splitRatio (demo seed baseline).
      expect(net, closeTo(230.0, 0.0001));
    });
  });
}
