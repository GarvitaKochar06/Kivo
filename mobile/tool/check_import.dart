import '../lib/statements.dart';
import '../lib/imports.dart';
import '../lib/book.dart';

void main() {
  final empty = Book.empty();
  final statement = ImportBatch(empty, statementExample, '2026-04-01');
  if (statement.apply(empty).on('2026-04-01').balance != 9790000)
    throw StateError('Debit or credit parsing');
  if (parseLine('"Cafe, One","a""b",').join('|') != 'Cafe, One|a"b|')
    throw StateError('Quote handling');

  const date = '2026-04-01';
  final batch = ImportBatch(empty, exampleCsv, date);
  final book = batch.apply(empty);
  final snap = book.on(date);
  if (snap.balance != 9790000 ||
      snap.spent != 210000 ||
      batch.added.length != 4 ||
      ImportBatch(book, exampleCsv, date).duplicates != 4)
    throw StateError('Sample mismatch');
  for (final bad in ['-0', '-123.999', 'NaN', '-1201', '1,000']) {
    bool failed = false;
    try {
      ImportBatch(book, exampleCsv.replaceAll('-1200', bad), date);
    } on FormatException {
      failed = true;
    }
    if (!failed) throw StateError('Invalid or conflicting row accepted');
  }
  if (empty.items.isNotEmpty || book.items.length != 4)
    throw StateError('Unexpected mutation');
  print(
    'Import, exact totals, duplicate handling, conflict and malformed input checks passed.',
  );
}
