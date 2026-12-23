import 'dart:convert';

import 'package:spendex/receipt.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendex/month.dart';
import 'package:spendex/book.dart';
import 'package:spendex/backup.dart';
import 'package:spendex/planner.dart';
import 'package:flutter/material.dart';

RecordItem item(String day, String name, int n, String type) => RecordItem(
  day + name,
  name,
  type,
  n,
  istInstant(day, 10, 0).millisecondsSinceEpoch,
);
void main() {
  test('review receipt totals', () {
    final r = ReceiptDraft.parse(
      'Cafe Day\nSubtotal 500\nGrand Total INR 1,200.50\nTotal 300',
    );
    expect(r.amount, 120050);
    expect(r.name, 'Cafe Day');
    expect(ReceiptDraft.parse('Tax 150\nSubtotal 450').amount, isNull);
  });

  final book = Book([
    item('2026-03-10', 'Music', -19900, 'Bills'),
    item('2026-04-01', 'Salary', 1000000, 'Income'),
    item('2026-04-02', 'Blinkit', -20000, 'Groceries'),
    item('2026-04-03', 'Blinkit', -25000, 'Groceries'),
    item('2026-04-04', 'Blinkit', 20000, 'Refund'),
    item('2026-04-10', 'Music', -19900, 'Bills'),
    item('2026-04-25', 'Future', -1000, 'Other'),
  ], {}).target('2026-04', 500000);
  test('month, dates, refunds, recurring charges and goals', () {
    final m = Month(book, '2026-04-10');
    expect(m.income, 1000000);
    expect(m.refunds, 20000);
    expect(m.net, 955100);
    expect(m.matched.length, 1);
    expect(m.recurring.single.name, 'Music');
    expect(m.repeats['blinkit']!.length, 2);
    expect(m.allowance, 455100 ~/ 21);
    expect(m.answer('Blinkit pe kitna kharcha?'), contains('450'));
    expect(m.answer('आज कितना खर्च हुआ'), contains('199'));
    expect(book.on('2026-04-04').income, 0);
    expect(book.on('2026-04-04').balance, 955100);
    expect(Book.read({'items': [], 'budgets': {}}).goals, isEmpty);
    expect(Book.read(jsonDecode(jsonEncode(book))).goals, book.goals);
    Backup.checkBook(book);
    expect(
      () => Backup.checkBook(book.target('2026-04', -1)),
      throwsFormatException,
    );
  });
  testWidgets('target and queries', (t) async {
    Book? changed;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Planner(
              book: book,
              date: '2026-04-10',
              onChange: (next) async {
                changed = next;
              },
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Edit savings target'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), '1000');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Save target'));
    await t.tap(find.text('Save target'));
    await t.pumpAndSettle();
    expect(changed!.goals['2026-04'], 100000);
    await t.ensureVisible(find.text('Aaj ka kharcha'));
    await t.tap(find.text('Aaj ka kharcha'));
    await t.pumpAndSettle();
    expect(find.textContaining('Selected day'), findsOneWidget);
  });
}
