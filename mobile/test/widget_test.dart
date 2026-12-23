import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:spendex/main.dart';
import 'package:spendex/ledger.dart';

void main() {
  testWidgets('purchase preview and editable shortcut', (t) async {
    t.view.physicalSize = const Size(1280, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const Spendex());
    expect(find.text('Spending mix'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('preview')), '800');
    await t.pumpAndSettle();
    expect(find.textContaining('Over budget by'), findsOneWidget);
    await t.tap(find.text('Add Blinkit'));
    await t.pumpAndSettle();
    expect(find.text('650.00'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.textContaining('98,450'), findsNWidgets(2));
  });
  testWidgets('desktop overview and navigation', (t) async {
    t.view.physicalSize = const Size(1280, 860);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const Spendex());
    expect(find.byType(NavigationBar), findsNothing);
    expect(
      t.getTopLeft(find.text('Latest activity')).dx,
      greaterThan(t.getTopLeft(find.text('Estimated balance')).dx),
    );
    await t.tap(find.text('View all'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'groceries');
    await t.pumpAndSettle();
    expect(find.textContaining('Groceries ·'), findsOneWidget);
    expect(find.text('Salary'), findsNothing);
    await t.tap(find.text('Insights'));
    await t.pumpAndSettle();
    expect(find.text('Spending by category'), findsOneWidget);
  });
  test('INR and exact paise', () {
    expect(inr(10000000), '₹1,00,000');
    expect(inr(-101), '−₹1.01');
    expect(parseMoney('1.2'), 120);
    expect(parseMoney('1.235'), isNull);
    expect(parseMoney('-1'), isNull);
  });
  testWidgets('sample day and privacy', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const Spendex());
    expect(find.text('₹99,100'), findsOneWidget);
    await t.tap(find.text('Evening'));
    await t.pumpAndSettle();
    expect(find.text('₹97,900'), findsOneWidget);
    expect(find.text('₹600 over'), findsOneWidget);
    await t.tap(find.byTooltip('Hide amounts'));
    await t.pumpAndSettle();
    expect(find.textContaining('₹'), findsNothing);
    await t.tap(find.text('Recap'));
    await t.pumpAndSettle();
    expect(find.textContaining('₹'), findsNothing);
  });
  testWidgets('manual expense', (t) async {
    await t.pumpWidget(const Spendex());
    await t.tap(find.text('Expense'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Metro');
    await t.enterText(find.byType(TextFormField).last, '32.25');
    await t.ensureVisible(find.text('Save'));
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('₹99,067.75'), findsOneWidget);
  });
}
