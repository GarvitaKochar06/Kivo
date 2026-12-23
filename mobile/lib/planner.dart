import 'package:flutter/material.dart';

import 'book.dart';
import 'month.dart';
import 'lab.dart';
import 'ledger.dart';

class Planner extends StatefulWidget {
  final Book book;
  final String date;
  final bool demo;
  final Future<void> Function(Book) onChange;
  const Planner({
    super.key,
    this.demo = false,
    required this.book,
    required this.date,
    required this.onChange,
  });
  @override
  State<Planner> createState() => _PlannerState();
}

class _PlannerState extends State<Planner> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  String question = '', target = '', cost = '';
  bool editing = false;
  Widget row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    final m = Month(widget.book, widget.date);
    final snap = widget.book.on(widget.date);
    final price = parseMoney(cost);
    final goal = parseMoney(target);
    final progress = m.goal == 0
        ? 0.0
        : (m.net / m.goal).clamp(0.0, 1.0).toDouble();
    final change = m.spent - m.previous;
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Monthly recap', style: Theme.of(context).textTheme.titleLarge),
        Text('Through ${widget.date} · Recorded entries only'),
        const SizedBox(height: 10),
        row('Income', inr(m.income)),
        row('Purchases', inr(m.spent)),
        row('Refunds', inr(m.refunds)),
        const Divider(),
        row('Net cash flow', inr(m.net)),
        if (m.previousLogged)
          Text(
            '${inr(change.abs())} ${change > 0 ? "more" : "less"} spent vs. last month through the same day.',
          ),
        const SizedBox(height: 10),
        row('Savings target', m.goal == 0 ? 'Not set' : inr(m.goal)),
        if (m.goal > 0) ...[
          LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 8),
          Text(
            m.net >= m.goal
                ? 'Target covered by recorded cash flow.'
                : '${inr(m.goal - m.net)} short of target.',
          ),
        ],
        row('Daily allowance', inr(m.allowance < 0 ? 0 : m.allowance)),
        Text(
          'Monthly net minus target, spread over ${m.days} days including this date. Excludes future bills.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (!editing)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.flag_outlined),
              label: Text(
                m.goal == 0 ? 'Set savings target' : 'Edit savings target',
              ),
              onPressed: () => setState(() {
                editing = true;
                target = m.goal == 0 ? '' : (m.goal / 100).toStringAsFixed(2);
              }),
            ),
          )
        else ...[
          const SizedBox(height: 12),
          TextFormField(
            initialValue: target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Target in INR',
              errorText: target.isNotEmpty && goal == null
                  ? 'Enter a positive amount'
                  : null,
            ),
            onChanged: (v) => setState(() => target = v),
          ),
          Wrap(
            children: [
              TextButton(
                onPressed: () => setState(() => editing = false),
                child: const Text('Cancel'),
              ),
              if (m.goal > 0)
                TextButton(
                  onPressed: () {
                    setState(() => editing = false);
                    widget.onChange(widget.book.target(m.key, null));
                  },
                  child: const Text('Clear target'),
                ),
              FilledButton(
                onPressed: goal == null
                    ? null
                    : () {
                        setState(() => editing = false);
                        final current = parseMoney(target);
                        if (current != null)
                          widget.onChange(widget.book.target(m.key, current));
                      },
                child: const Text('Save target'),
              ),
            ],
          ),
        ],
      ],
    );
    final tools = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Ask Spendex', style: Theme.of(context).textTheme.titleLarge),
        const Text('Search this month in English, Hindi or Hinglish.'),
        const SizedBox(height: 12),
        TextField(
          controller: search,
          decoration: const InputDecoration(
            hintText: 'Blinkit pe kitna kharcha?',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => question = v),
        ),
        if (question.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              m.answer(question),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        Wrap(
          spacing: 6,
          children: [
            for (final q in ['Aaj ka kharcha', 'Balance', 'Refunds'])
              ActionChip(
                label: Text(q),
                onPressed: () => setState(() {
                  question = q;
                  search.text = q;
                }),
              ),
          ],
        ),
        const Divider(height: 26),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Recurring payments'),
          subtitle: Text('${m.recurring.length} possible monthly charges'),
          children: [
            const Text(
              'Same merchant and amount, 26–35 days apart. Verify before treating as a subscription.',
            ),
            for (final e in m.recurring)
              row('${e.name} · last ${e.day}', inr(-e.amount)),
          ],
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Repeat purchases'),
          subtitle: Text('${m.repeats.length} merchants visited twice or more'),
          children: [
            for (final g in m.repeats.values)
              row(
                '${g.first.name} × ${g.length}',
                inr(g.fold<int>(0, (n, e) => n - e.amount)),
              ),
          ],
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Refund review'),
          children: [
            const Text(
              'Mark a credit as Refund in the journal. Matches use the same merchant and full amount. Confirm with your statement.',
            ),
            for (final e in m.pairs)
              row(
                '${e.name} · ${m.matched.contains(e.id) ? "Possible match" : "Unmatched"}',
                inr(e.amount),
              ),
          ],
        ),
        const BillSplit(),
        if (!widget.demo)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Preview a purchase'),
            children: [
              TextField(
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Price in INR'),
                onChanged: (v) => setState(() => cost = v),
              ),
              if (price != null) ...[
                row('New balance', inr(snap.balance - price)),
                row('Monthly net', inr(m.net - price)),
                if (snap.budget != null)
                  row(
                    'Daily budget left',
                    inr(snap.budget! - snap.spent - price),
                  ),
              ] else if (cost.isNotEmpty)
                const Text('Enter a positive amount.'),
            ],
          ),
      ],
    );
    Widget box(Widget child) => Card(
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: LayoutBuilder(
        builder: (context, c) => c.maxWidth >= 850
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 9, child: box(summary)),
                  const SizedBox(width: 24),
                  Expanded(flex: 12, child: box(tools)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  box(summary),
                  const SizedBox(height: 14),
                  box(tools),
                ],
              ),
      ),
    );
  }
}
