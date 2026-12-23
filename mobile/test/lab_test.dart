import 'package:flutter_test/flutter_test.dart';
import 'package:spendex/book.dart';
import 'package:spendex/insights.dart';
import 'package:spendex/lab.dart';

void main() {
  test('forecast uses sufficient history and flags a synthetic outlier', () {
    const day = '2026-04-30';
    final r = SpendingReview(demoHistory(day), day);
    expect(r.modelWeek, greaterThan(0));
    expect(r.flagged.single.name, 'New Cafe');
    expect(SpendingReview(Book.empty(), day).modelWeek, isNull);
  });
  test('shares sum to the original paise', () {
    for (int n = 2; n <= 100; n++) {
      final (base, extra) = splitBill(10001, n);
      expect(base * n + extra, 10001);
      expect(extra, lessThan(n));
    }
  });
}
