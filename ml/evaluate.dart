import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../mobile/lib/insights.dart';
import '../mobile/lib/book.dart';
import '../mobile/tool/check_insights.dart' show holdout;

// Fictitious merchants and seeded expenses only. No read access to the vault.
void main() {
  final labels = [...examples.keys];
  final results = [
    for (final c in labels)
      for (final name in holdout[c]!)
        [
          name,
          c,
          merchantModel.predict(name) ?? 'Review',
          merchantModel.predict(name, abstain: false) ?? 'Review',
        ],
  ];
  const seed = 41017;
  final rng = Random(seed);
  final weeks = <List<int>>[];
  final counts = [0, 0, 0, 0];
  for (var stream = 0; stream < 12; stream++) {
    final base = 12000 + rng.nextInt(60000);
    final book = Book.empty();
    final injected = <String>{};
    final start = DateTime.utc(2025, 1, 6);
    int? last, estimate;
    for (var i = 0; i < 168; i++) {
      final day = start.add(Duration(days: i));
      if (rng.nextDouble() > .13) {
        final n =
            base *
            (day.weekday >= 6 ? 1.35 : 1) *
            (0.45 + rng.nextDouble() * 1.1) *
            (1 + i / 700);
        final spike = rng.nextDouble() < .035;
        if (spike) injected.add('$i');
        final item = RecordItem(
          '$i',
          'Sample',
          'Dining',
          -(n * (spike ? 2 + rng.nextDouble() * 4 : 1)).round(),
          day.millisecondsSinceEpoch,
        );
        book.items.add(item);
      }
      if (day.weekday != 7) continue;
      final review = SpendingReview(book, istDay(day));
      if (estimate != null && last != null) {
        weeks.add([review.week, estimate, last]);
        for (final item in review.expenses) {
          final actual = injected.contains(item.id);
          final flag = review.unusual.contains(item);
          counts[actual ? (flag ? 0 : 2) : (flag ? 1 : 3)]++;
        }
      }
      last = review.week;
      estimate = review.nextWeek;
    }
  }
  final data = {
    'labels': labels,
    'train': examples.values.expand((e) => e).length,
    'rows': results,
    'seed': seed,
    'weeks': weeks,
    'counts': counts,
  };
  final dir = File.fromUri(Platform.script).parent;
  final template = File('${dir.path}/template.html').readAsStringSync();
  File('${dir.path}/report.html')
      .writeAsStringSync(template.replaceFirst('/*RESULT*/', jsonEncode(data)));
  for (int index in [1, 2]) {
    final error = weeks
        .map((w) => (w[0] - w[index]).abs())
        .reduce((a, b) => a + b);
    print('MAE in rupees for column $index: ${error / weeks.length / 100}');
  }
  print('${weeks.length} forecast windows. TP FP FN TN $counts');
}
