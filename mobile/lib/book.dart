// Separate from the walkthrough. All timestamps are UTC milliseconds.
String istDay(DateTime instant) => instant
    .toUtc()
    .add(const Duration(hours: 5, minutes: 30))
    .toIso8601String()
    .substring(0, 10);
DateTime istInstant(String day, int hour, int minute) => DateTime.parse(
  '${day}T${hour.toString().padLeft(2, "0")}:${minute.toString().padLeft(2, "0")}:00+05:30',
);

class RecordItem {
  final String id, name, category;
  final int amount, timestamp;
  const RecordItem(
    this.id,
    this.name,
    this.category,
    this.amount,
    this.timestamp,
  );
  DateTime get instant =>
      DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true);
  String get day => istDay(instant);
  String get clock => instant
      .add(const Duration(minutes: 330))
      .toIso8601String()
      .substring(11, 16);
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'amount': amount,
    'timestamp': timestamp,
  };
  factory RecordItem.read(Map<String, dynamic> json) => RecordItem(
    json['id'],
    json['name'],
    json['category'],
    json['amount'],
    json['timestamp'],
  );
}

class Book {
  final List<RecordItem> items;
  final Map<String, int> budgets;
  final Map<String, int> goals;
  Book(this.items, this.budgets, [this.goals = const {}]);
  Book target(String month, int? value) {
    final updated = {...goals};
    if (value == null) {
      updated.remove(month);
    } else {
      updated[month] = value;
    }
    return Book(items, budgets, updated);
  }

  factory Book.empty() => Book([], {});
  factory Book.read(Map<String, dynamic> data) => Book(
    [for (final x in data['items']) RecordItem.read(x)],
    Map<String, int>.from(data['budgets']),
    Map<String, int>.from(data['goals'] ?? {}),
  );
  Map<String, dynamic> toJson() => {
    'items': items,
    'budgets': budgets,
    'goals': goals,
  };
  Book changed(RecordItem entry, {bool remove = false}) => Book(
    [
      for (final i in items)
        if (i.id != entry.id) i,
      if (!remove) entry,
    ],
    budgets,
    goals,
  );
  Book withBudget(String day, int amount) =>
      Book(items, {...budgets, day: amount}, goals);
  Snapshot on(String day) => Snapshot(this, day);
}

class Snapshot {
  int opening = 0, refunds = 0, income = 0, spent = 0;
  final int? budget;
  final entries = <RecordItem>[];
  final categories = <String, int>{};
  int get balance => opening + income + refunds - spent;
  Snapshot(Book book, String date) : budget = book.budgets[date] {
    for (final item in book.items) {
      final order = item.day.compareTo(date);
      if (order < 0) opening += item.amount;
      if (order != 0) continue;
      entries.add(item);
      if (item.category == 'Refund') {
        refunds += item.amount;
      } else if (item.amount > 0) {
        income += item.amount;
      } else {
        spent -= item.amount;
        categories.update(
          item.category,
          (v) => v - item.amount,
          ifAbsent: () => -item.amount,
        );
      }
    }
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}
