import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suii/celebration_store.dart';
import 'package:suii/kit.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a celebration raises the total and the combo together', () async {
    final store = await CelebrationStore.load();

    expect(store.celebrate(), 1);
    expect(store.celebrate(), 2);
    expect(store.total, 2);
    expect(store.bestCombo, 2);
  });

  test('breaking a combo keeps the best one on record', () async {
    final store = await CelebrationStore.load()
      ..celebrate()
      ..celebrate()
      ..celebrate();

    store.breakCombo();

    expect(store.combo, 0);
    expect(store.bestCombo, 3);
    expect(store.celebrate(), 1, reason: 'the next tap starts a fresh streak');
  });

  test('totals and kit choice survive a reload', () async {
    final first = await CelebrationStore.load()
      ..celebrate()
      ..selectKit('away');

    final second = await CelebrationStore.load();

    expect(second.total, first.total);
    expect(second.kitId, 'away');
  });

  test('reset clears the record and relocks the paid kits', () async {
    final store = await CelebrationStore.load();
    for (var i = 0; i < 120; i++) {
      store.celebrate();
    }
    expect(kitById('night').isUnlocked(store.total), isTrue);

    await store.reset();

    expect(store.total, 0);
    expect(store.bestCombo, 0);
    expect(kitById('night').isUnlocked(store.total), isFalse);
  });
}
