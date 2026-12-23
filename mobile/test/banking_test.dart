import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendex/banking.dart';
import 'package:spendex/main.dart';
import 'package:spendex/import_dialog.dart';
import 'package:spendex/imports.dart';
import 'package:spendex/statements.dart';
import 'package:spendex/book.dart';

void main() {
  test('consent, incremental demo sync, refresh and disconnect', () {
    final bank = DemoBank();
    expect(() => bank.sync(0), throwsStateError);
    bank.link();
    for (int i = 0; i < 4; i++) {
      bank.sync(i);
      expect(bank.balance, [10000000, 9975000, 9910000, 9790000][i]);
    }
    bank.sync(3);
    expect(bank.entries.length, 4);
    bank.disconnect();
    expect(bank.entries, isEmpty);
    expect(bank.synced, isNull);
  });
  testWidgets('bank demo only connects after consent', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const Spendex());
    await t.tap(find.text('Banking'));
    await t.pumpAndSettle();
    expect(find.text('Spendex Test Bank'), findsOneWidget);
    expect(
      t
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Connect demo account'),
          )
          .onPressed,
      isNull,
    );
    await t.tap(find.byType(Checkbox));
    await t.pumpAndSettle();
    await t.tap(find.text('Connect demo account'));
    await t.pumpAndSettle();
    expect(find.text('Simulated balance'), findsOneWidget);
    await t.tap(find.text('Sync next purchase'));
    await t.pumpAndSettle();
    expect(find.text('₹99,750'), findsOneWidget);
  });
  testWidgets('statement requires a reviewed import', (t) async {
    final source = Book.empty();
    ImportBatch? result;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              onPressed: () async {
                result = await showDialog<ImportBatch>(
                  context: ctx,
                  builder: (_) => ImportDialog(
                    book: source,
                    today: '2026-04-01',
                    hidden: false,
                    initialCsv: statementExample,
                  ),
                );
              },
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    expect(find.text('Review entries'), findsOneWidget);
    expect(source.items, isEmpty);
    await t.tap(find.text('Import'));
    await t.pumpAndSettle();
    expect(result!.apply(source).on('2026-04-01').balance, 9790000);
  });
}
