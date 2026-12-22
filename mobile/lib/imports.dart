import 'book.dart';
import 'ledger.dart';
import 'insights.dart';

const exampleCsv = '''reference,date,time,merchant,amount
sample01,2026-04-01,08:00,Salary,100000
sample02,2026-04-01,10:00,Coffee House,-250
sample03,2026-04-01,14:00,Blinkit,-650
sample04,2026-04-01,18:00,Amazon,-1200''';

class ImportBatch {
  final added = <RecordItem>[];
  int duplicates = 0;
  ImportBatch(Book book, String csv, String today) {
    final rows = csv.trim().replaceAll('\r', '').split('\n');
    if (rows.length < 2 ||
        rows.length > 501 ||
        rows.first.trim().toLowerCase() !=
            'reference,date,time,merchant,amount') {
      throw const FormatException(
        'Use the five sample headers and 1–500 data rows.',
      );
    }
    final existing = {for (final e in book.items) e.id: e};
    for (int n = 1; n < rows.length; n++) {
      final fields = rows[n].split(',').map((s) => s.trim()).toList();
      if (fields.length != 5)
        throw FormatException('Expected five columns on line ${n + 1}.');
      final [ref, day, time, name, raw] = fields;
      final debit = raw.startsWith('-');
      final value = parseMoney(raw.replaceFirst(RegExp(r'^[+-]'), ''));
      final moment = DateTime.tryParse('${day}T$time:00+05:30');
      if (!RegExp(r'^[A-Za-z0-9._-]{1,64}$').hasMatch(ref) ||
          name.isEmpty ||
          name.length > 48 ||
          !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time) ||
          moment == null ||
          istDay(moment) != day ||
          day.compareTo(today) > 0 ||
          day.compareTo('2000-01-01') < 0 ||
          value == null) {
        throw FormatException(
          'Check reference, date, time, merchant or amount on line ${n + 1}.',
        );
      }
      final item = RecordItem(
        'csv-$ref',
        name,
        debit ? (suggest(book, name) ?? 'Other') : 'Income',
        debit ? -value : value,
        moment.millisecondsSinceEpoch,
      );
      final previous = existing[item.id];
      if (previous != null) {
        if (previous.name != item.name ||
            previous.timestamp != item.timestamp ||
            previous.amount != item.amount) {
          throw FormatException(
            'Reference conflict on line ${n + 1}. Nothing imported.',
          );
        }
        duplicates++;
        continue;
      }
      added.add(item);
      existing[item.id] = item;
    }
  }
  Book apply(Book book) => Book([...book.items, ...added], book.budgets);
}
