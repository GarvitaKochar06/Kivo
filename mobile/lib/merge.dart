import 'book.dart';

/// A backup can only contribute missing rows. Local edits win.
class MergePreview {
  final Book local;
  final additions = <RecordItem>[];
  final conflicts = <String>[];
  final budgets = <String, int>{};
  final goals = <String, int>{};
  int unchanged = 0;
  int get count => additions.length + budgets.length + goals.length;
  MergePreview(this.local, Book other) {
    final byId = {for (final e in local.items) e.id: e};
    for (final item in other.items) {
      final old = byId[item.id];
      if (old == null) {
        additions.add(item);
      } else if (old.name == item.name &&
          old.category == item.category &&
          old.amount == item.amount &&
          old.timestamp == item.timestamp) {
        unchanged++;
      } else {
        conflicts.add('Transaction on ${item.day}');
      }
    }
    void compare(
      String type,
      Map<String, int> before,
      Map<String, int> after,
      Map<String, int> extra,
    ) {
      for (final pair in after.entries) {
        if (!before.containsKey(pair.key)) {
          extra[pair.key] = pair.value;
        } else if (before[pair.key] != pair.value) {
          conflicts.add('$type · ${pair.key}');
        } else {
          unchanged++;
        }
      }
    }

    compare('Daily budget', local.budgets, other.budgets, budgets);
    compare('Monthly target', local.goals, other.goals, goals);
  }
  Book apply(Set<String> excluded) => Book(
    [...local.items, ...additions.where((e) => !excluded.contains(e.id))],
    {...local.budgets, ...budgets},
    {...local.goals, ...goals},
  );
}
