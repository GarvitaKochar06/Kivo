import '../lib/backup.dart';
import '../lib/book.dart';
import '../lib/vault.dart';

void check(bool pass) {
  if (!pass) throw StateError('check failed');
}

Future<void> main() async {
  final start = istInstant('2026-04-01', 0, 0);
  check(
    istDay(start.subtract(const Duration(milliseconds: 1))) == '2026-03-31',
  );
  check(istDay(start) == '2026-04-01');
  final salary = RecordItem(
    'a',
    'Salary',
    'Income',
    10000000,
    start.millisecondsSinceEpoch - 1,
  );
  final coffee = RecordItem(
    'b',
    'Cafe',
    'Dining',
    -25000,
    start.millisecondsSinceEpoch,
  );
  final b = Book.empty()
      .changed(salary)
      .changed(coffee)
      .withBudget('2026-04-01', 150000);
  final snap = b.on('2026-04-01');
  check(
    snap.opening == 10000000 &&
        snap.balance == 9975000 &&
        snap.spent == 25000 &&
        snap.budget == 150000,
  );
  check(b.on('2026-04-02').budget == null);
  final moved = b.changed(
    RecordItem('b', 'Cafe', 'Dining', -100, start.millisecondsSinceEpoch - 5),
  );
  check(
    moved.on('2026-04-01').opening == 9999900 &&
        moved.on('2026-04-01').spent == 0,
  );
  check(
    moved.changed(coffee, remove: true).on('2026-04-01').balance == 10000000,
  );
  print('IST, budget, carry, edit and delete passed');
  final vault = await Vault.derive('synthetic-only-fixture', null);
  final payload = await vault.seal(b);
  check(!payload.contains('Salary'));
  final restored = await Backup.read(payload, 'synthetic-only-fixture');
  check(restored.on('2026-04-01').balance == 9975000);
  final other = await Vault.derive('wrong-test-password', payload);
  bool refused = false;
  try {
    await other.open(payload);
  } catch (_) {
    refused = true;
  }
  check(refused);
  for (final bad in ['{}', 'not a backup', '[]']) {
    bool rejected = false;
    try {
      Backup.validate(bad);
    } catch (_) {
      rejected = true;
    }
    check(rejected);
  }
  bool duplicate = false;
  try {
    Backup.checkBook(Book([salary, salary], {}));
  } catch (_) {
    duplicate = true;
  }
  check(duplicate);
  final fresh = await other.seal(restored);
  check((await other.open(fresh)).budgets['2026-04-01'] == 150000);
  print('Backup validation and re-encryption passed');
  print('Encrypted round trip and incorrect passphrase checks passed');
}
