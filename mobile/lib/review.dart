import 'package:flutter/material.dart';

import 'insights.dart';
import 'book.dart';

class WeekReview extends StatelessWidget {
  final Book book;
  final String date;
  final String Function(int) cash;
  final bool hidden;
  const WeekReview({
    super.key,
    required this.book,
    required this.date,
    required this.cash,
    required this.hidden,
  });

  @override
  Widget build(BuildContext context) {
    final data = SpendingReview(book, date);
    final delta = data.week - data.previous;
    final peak = data.totals.skip(21).fold<int>(1, (a, b) => a > b ? a : b);
    final merchants =
        data.byMerchant.keys.where((k) => data.frequency[k]! > 1).toList()
          ..sort((a, b) => data.byMerchant[b]!.compareTo(data.byMerchant[a]!));
    final end = DateTime.parse('${date}T00:00Z');
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: const Color(0xfff3e9e4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: const Icon(Icons.insights_outlined),
        title: const Text(
          '7-day spending',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${cash(data.week)}  ·  Ending $date'),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
        children: [
          if (!hidden) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: Tooltip(
                      message: cash(data.totals[21 + i]),
                      child: Column(
                        children: [
                          Container(
                            width: 17,
                            height: 3 + 69.0 * data.totals[21 + i] / peak,
                            decoration: BoxDecoration(
                              color: data.totals[21 + i] == 0
                                  ? const Color(0xffe5d8d1)
                                  : i == 6
                                  ? const Color(0xff792f48)
                                  : const Color(0xffbf9658),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(weekdays[(end.weekday + i - 7) % 7]),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              delta == 0
                  ? 'Same spend as the previous seven days'
                  : '${cash(delta.abs())} ${delta > 0 ? "more" : "less"} than the previous seven days.',
            ),
          ],
          const Divider(height: 26),
          if (merchants.isNotEmpty) ...[
            const Text(
              'Repeat purchases',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            for (final m in merchants.take(3))
              Text(
                '${data.expenses.firstWhere((e) => e.name.trim().toLowerCase() == m).name}  × ${data.frequency[m]}    ${cash(data.byMerchant[m]!)}',
              ),
            const SizedBox(height: 12),
          ],
          if (data.unusual.isNotEmpty) ...[
            const Text(
              'Larger than usual',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            for (final e in data.unusual.reversed.take(3))
              Text('${e.name}  ·  ${e.category}  ·  ${cash(-e.amount)}'),
            const Text('Compared with earlier entries in the same category.'),
            const SizedBox(height: 12),
          ],
          if (!hidden && data.flagged.isNotEmpty) ...[
            const Text(
              'Model review',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            for (final e in data.flagged.reversed.take(4))
              Text('${e.name} · ${cash(-e.amount)}'),
            const Text(
              'Unusual size or unfamiliar merchant relative to recent entries. These are suggestions to check, not fraud decisions.',
            ),
            const SizedBox(height: 12),
          ],
          const Text(
            'Next 7 days',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            data.nextWeek == null
                ? 'Add expenses on at least 14 days across four weeks for a spending estimate.'
                : '${cash(data.nextWeek!)} estimated spending based on your four-week average. Missing days count as zero.',
          ),
          if (!hidden && data.modelWeek != null) ...[
            const SizedBox(height: 8),
            Text(
              'Regression estimate · ${cash(data.modelWeek!)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const Text(
              'Both experimental models were trained on synthetic data. Missing entries can distort results.',
            ),
          ],
        ],
      ),
    );
  }
}
