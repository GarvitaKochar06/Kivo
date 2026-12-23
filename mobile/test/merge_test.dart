import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendex/book.dart';
import 'package:spendex/merge.dart';
import 'package:spendex/imports.dart';
import 'package:spendex/insights.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('local edits survive merges, excluded entries stay out', () {
    const a = RecordItem('x', 'Cafe', 'Dining', -100, 1000000000000);
    const edit = RecordItem('x', 'Cafe', 'Dining', -200, 1000000000000);
    const b = RecordItem('b', 'Metro', 'Transport', -500, 1000000000000);
    final here = Book([edit], {'2026-04-01': 300}, {'2026-04': 50});
    final there = Book([a, b], {'2026-04-01': 400}, {'2026-03': 60});
    final review = MergePreview(here, there);
    expect(review.conflicts.length, 2);
    expect(review.apply({'b'}).items.single.amount, -200);
    final combined = review.apply({});
    expect(combined.items.length, 2);
    expect(combined.budgets['2026-04-01'], 300);
    expect(combined.goals.length, 2);
    final again = MergePreview(combined, there);
    expect(again.count, 0);
    expect(again.unchanged, 2);
  });
  test('bundled sample imports once and exercises both models', () async {
    final csv = await rootBundle.loadString('assets/forecast-sample.csv');
    const date = '2026-04-30';
    final b = ImportBatch(Book.empty(), csv, date).apply(Book.empty());
    expect(b.items.length, 93);
    expect(b.on(date).balance, 17155400);
    expect(ImportBatch(b, csv, date).duplicates, 93);
    final r = SpendingReview(b, date);
    expect(r.modelWeek, 457795);
    expect(r.flagged.single.day, '2026-04-29');
  });
}
