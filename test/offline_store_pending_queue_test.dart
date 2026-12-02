import 'package:coparentes/data/local/offline_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OfflineStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    store = OfflineStore(preferences: prefs);
  });

  test('appendPendingAction assigns actionId', () async {
    await store.appendPendingAction({
      'type': 'messaging.sendMessage',
      'payload': {'content': 'a'},
    });
    final actions = store.getPendingActions();
    expect(actions, hasLength(1));
    expect(actions.first['actionId'], isA<String>());
    expect((actions.first['actionId'] as String).isNotEmpty, isTrue);
  });

  test('ensurePendingActionIds migrates legacy rows', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'coparentes_pending_actions_v1',
      '[{"type":"finances.createExpense","payload":{}}]',
    );
    store = OfflineStore(preferences: prefs);

    final withIds = await store.ensurePendingActionIds();
    expect(withIds, hasLength(1));
    expect(withIds.first['actionId'], isA<String>());
    expect(store.getPendingActions().first['actionId'], withIds.first['actionId']);
  });

  test('removeHandledPendingActions keeps actions appended during sync', () async {
    await store.appendPendingAction({
      'type': 'messaging.sendMessage',
      'actionId': 'a1',
      'payload': {'content': '1'},
    });
    await store.appendPendingAction({
      'type': 'finances.createExpense',
      'actionId': 'a2',
      'payload': {},
    });

    // Simulate sync handling a1 while a3 is appended mid-flight.
    await store.appendPendingAction({
      'type': 'messaging.sendMessage',
      'actionId': 'a3',
      'payload': {'content': '3'},
    });
    await store.removeHandledPendingActions({'a1', 'a2'});

    final left = store.getPendingActions();
    expect(left.map((a) => a['actionId']), ['a3']);
  });

  test('runExclusivePendingSync skips overlapping runners', () async {
    var runs = 0;
    final first = store.runExclusivePendingSync(() async {
      runs++;
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    final second = store.runExclusivePendingSync(() async {
      runs++;
    });
    await Future.wait([first, second]);
    expect(runs, 1);
  });
}
