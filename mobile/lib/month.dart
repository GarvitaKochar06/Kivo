import 'book.dart';
import 'ledger.dart';

class Month {
  final Book book;
  final String date;
  String get key => date.substring(0, 7);
  int get goal => book.goals[key] ?? 0;
  int income = 0, spent = 0, refunds = 0, previous = 0;
  int get net => income + refunds - spent;
  int get days => DateTime.utc(end.year, end.month + 1, 0).day - end.day + 1;
  int get allowance => (net - goal) ~/ days;
  late final DateTime end;
  final entries = <RecordItem>[];
  final repeats = <String, List<RecordItem>>{};
  final recurring = <RecordItem>[];
  final pairs = <RecordItem>[];
  final matched = <String>{};
  bool previousLogged = false;
  Month(this.book, this.date) {
    end = DateTime.parse('${date}T00:00Z');
    final prior = DateTime.utc(
      end.year,
      end.month - 1,
    ).toIso8601String().substring(0, 7);
    final history = <String, List<RecordItem>>{};
    final debits = <String, List<RecordItem>>{};
    final sorted = book.items.where((e) => e.day.compareTo(date) <= 0).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    for (final e in sorted) {
      final name = e.name.trim().toLowerCase();
      final id = '$name:${e.amount.abs()}';
      final current = e.day.startsWith(key);
      if (e.day.startsWith(prior) && int.parse(e.day.substring(8)) <= end.day) {
        previousLogged = true;
        if (e.amount < 0) previous -= e.amount;
      }
      if (e.amount < 0) {
        (debits[id] ??= []).add(e);
        (history[id] ??= []).add(e);
      } else if (e.category == 'Refund' && (debits[id]?.isNotEmpty ?? false)) {
        debits[id]!.removeLast();
        matched.add(e.id);
      }
      if (!current) continue;
      entries.add(e);
      if (e.amount < 0) {
        spent -= e.amount;
        (repeats[name] ??= []).add(e);
      } else if (e.category == 'Refund') {
        refunds += e.amount;
        pairs.add(e);
      } else {
        income += e.amount;
      }
    }
    repeats.removeWhere((k, v) => v.length < 2);
    for (final group in history.values) {
      if (group.length < 2) continue;
      final last = group.last;
      final diff = DateTime.parse('${last.day}T00:00Z')
          .difference(DateTime.parse('${group[group.length - 2].day}T00:00Z'))
          .inDays;
      if (diff >= 26 &&
          diff <= 35 &&
          (last.day.startsWith(key) || last.day.startsWith(prior)))
        recurring.add(last);
    }
  }
  String answer(String input) {
    final q = input.trim().toLowerCase().replaceAll('?', '').trim();
    if (q.isEmpty) return '';
    final today = RegExp(r'\b(today|aaj)\b').hasMatch(q) || q.contains('आज');
    final scope = today ? 'Selected day' : 'Month to date';
    final list = entries.where((e) => !today || e.day == date).toList();
    if (RegExp(r'\b(balance|bacha|left)\b|बचा|बैलेंस').hasMatch(q))
      return 'Recorded balance · ${inr(book.on(date).balance)}';
    if (RegExp(r'\b(income|salary|kamai)\b|आय').hasMatch(q))
      return '$scope · Income ${inr(list.where((e) => e.category == "Income").fold<int>(0, (a, e) => a + e.amount))}';
    if (q.contains('refund'))
      return '$scope · Refunds ${inr(list.where((e) => e.category == "Refund").fold<int>(0, (a, e) => a + e.amount))}';
    final words = q
        .split(RegExp(r'\s+'))
        .where(
          (w) => !{
            'aaj',
            'ka',
            'ki',
            'ke',
            'is',
            'mahine',
            'mein',
            'me',
            'pe',
            'par',
            'kitna',
            'hua',
            'kharcha',
            'kharch',
            'kiya',
            'hai',
            'how',
            'much',
            'did',
            'i',
            'spend',
            'spent',
            'on',
            'this',
            'month',
            'today',
            'expenses',
            'total',
            'आज',
            'खर्च',
            'कितना',
            'हुआ',
            'पर',
            'में',
            'इस',
            'महीने',
          }.contains(w),
        )
        .toList();
    final expenses = list
        .where(
          (e) =>
              e.amount < 0 &&
              words.every(
                (w) => '${e.name} ${e.category}'.toLowerCase().contains(w),
              ),
        )
        .toList();
    if (expenses.isEmpty && words.isNotEmpty)
      return 'No matching expenses. Try a merchant or category.';
    return '$scope · ${expenses.length} expenses · ${inr(expenses.fold<int>(0, (a, e) => a - e.amount))}';
  }
}
