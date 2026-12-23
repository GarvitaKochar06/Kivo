import 'package:flutter/material.dart';

import 'ledger.dart';
import 'book.dart';
import 'review.dart';

Book demoHistory(String date) {
  final end = DateTime.parse('${date}T00:00Z');
  final entries = <RecordItem>[];
  for (int i = 0; i < 28; i++) {
    final d = end.subtract(Duration(days: 27 - i));
    final key = d.toIso8601String().substring(0, 10);
    final amount = [180, 260, 190, 220, 245, 320, 140][i % 7] + (i ~/ 7) * 15;
    entries.add(
      RecordItem(
        'example$i',
        i == 26 ? 'New Cafe' : 'Coffee House',
        'Dining',
        i == 26 ? -185000 : -amount * 100,
        istInstant(key, 10, 5).millisecondsSinceEpoch,
      ),
    );
  }
  return Book(entries, {});
}

class Lab extends StatelessWidget {
  const Lab({super.key});
  @override
  Widget build(BuildContext context) {
    final date = istDay(DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Forecast lab', style: Theme.of(context).textTheme.titleLarge),
            const Text(
              'Explore a separate 28-day sample. Open the weekly review to compare forecasts and inspect a large purchase.',
            ),
            WeekReview(
              book: demoHistory(date),
              date: date,
              cash: inr,
              hidden: false,
            ),
          ],
        ),
      ),
    );
  }
}

(int, int) splitBill(int paise, int people) {
  if (paise <= 0 || people < 1 || people > 100) throw ArgumentError();
  return (paise ~/ people, paise % people);
}

class BillSplit extends StatefulWidget {
  const BillSplit({super.key});
  @override
  State<BillSplit> createState() => _BillSplitState();
}

class _BillSplitState extends State<BillSplit> {
  int? total;
  int people = 2;
  @override
  Widget build(BuildContext context) {
    final result = total == null ? null : splitBill(total!, people);
    return ExpansionTile(
      title: const Text('Split a bill'),
      tilePadding: EdgeInsets.zero,
      children: [
        TextField(
          decoration: const InputDecoration(labelText: 'Total bill in INR'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (s) => setState(() => total = parseMoney(s)),
        ),
        Row(
          children: [
            IconButton(
              onPressed: people > 2 ? () => setState(() => people--) : null,
              icon: const Icon(Icons.remove),
              tooltip: 'One fewer',
            ),
            Expanded(
              child: Text('$people people', textAlign: TextAlign.center),
            ),
            IconButton(
              onPressed: people < 100 ? () => setState(() => people++) : null,
              icon: const Icon(Icons.add),
              tooltip: 'One more',
            ),
          ],
        ),
        if (result != null)
          Text(
            result.$2 == 0
                ? '${inr(result.$1)} each'
                : '${result.$2} × ${inr(result.$1 + 1)} and ${people - result.$2} × ${inr(result.$1)}',
          ),
        const Text(
          'Calculation only. No money is sent.',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
