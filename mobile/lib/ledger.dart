class Entry {
  final String merchant, category, time;
  final int paise;
  const Entry(this.merchant, this.category, this.time, this.paise);
}

const sample = [
  Entry('Salary', 'Income', '8:00 am', 10000000),
  Entry('Coffee House', 'Dining', '10:00 am', -25000),
  Entry('Blinkit', 'Groceries', '2:00 pm', -65000),
  Entry('Amazon', 'Shopping', '6:00 pm', -120000),
];

int? parseMoney(String input) {
  final s = input.trim();
  if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(s)) return null;
  final bits = s.split('.');
  final value =
      int.parse(bits.first) * 100 +
      (bits.length > 1 ? int.parse(bits.last.padRight(2, '0')) : 0);
  return value > 0 ? value : null;
}

String inr(int paise) {
  final n = paise.abs();
  final digits = (n ~/ 100).toString();
  String result = '';
  for (int i = 0; i < digits.length; i++) {
    final left = digits.length - i;
    if (i > 0 && left >= 3 && left.isOdd) result += ',';
    result += digits[i];
  }
  if (n % 100 != 0) result += '.' + (n % 100).toString().padLeft(2, '0');
  return (paise < 0 ? '−' : '') + '₹' + result;
}

class Day {
  int stage = 2, budget = 150000;
  final manual = <Entry>[];
  List<Entry> get entries => [...sample.take(stage + 1), ...manual];
  int get balance => entries.fold(0, (sum, e) => sum + e.paise);
  int get spent =>
      entries.where((e) => e.paise < 0).fold(0, (sum, e) => sum - e.paise);
  int get remaining => budget - spent;
  Map<String, int> get categories {
    final result = <String, int>{};
    for (final e in entries.where((e) => e.paise < 0)) {
      result[e.category] = (result[e.category] ?? 0) - e.paise;
    }
    return result;
  }
}
