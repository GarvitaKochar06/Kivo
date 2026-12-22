import 'package:flutter/material.dart';

import 'ledger.dart';
import 'journal.dart';

const jade = Color(0xff093e38),
    ink = Color(0xff122e2b),
    muted = Color(0xff596e69),
    paper = Color(0xfffbfaf6);
void main() => runApp(const Kivo());

class Kivo extends StatelessWidget {
  const Kivo({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Kivo • Sample day',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: jade)
          .copyWith(primary: jade, onSurface: ink, surface: paper),
      scaffoldBackgroundColor: paper,
    ),
    home: const Home(),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Day day = Day();
  bool hidden = false;
  int tab = 0;
  String amount(int n) => hidden ? '••••' : inr(n);
  static const titles = ['Home', 'Activity', 'Insights', 'Recap'];
  static const times = ['Morning', 'Coffee', 'Blinkit', 'Evening'];
  Widget line(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(a, style: const TextStyle(color: muted)),
        ),
        Expanded(
          child: Text(
            b,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
  Widget title(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        letterSpacing: -.6,
      ),
    ),
  );
  Future<void> edit(bool budget) async {
    final form = GlobalKey<FormState>();
    String merchant = '', category = 'Dining', value = '';
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          MediaQuery.viewInsetsOf(ctx).bottom + 30,
        ),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title(budget ? 'Set daily budget' : 'Add demo expense'),
              const Text(
                'Use sample data only. Changes reset on reload.',
                style: TextStyle(color: muted),
              ),
              if (!budget) ...[
                TextFormField(
                  maxLength: 40,
                  decoration: const InputDecoration(labelText: 'Merchant'),
                  onChanged: (s) => merchant = s.trim(),
                  validator: (s) =>
                      merchant.isEmpty ? 'Enter a merchant' : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  items: [
                    for (final c in [
                      'Dining',
                      'Groceries',
                      'Shopping',
                      'Transport',
                      'Other',
                    ])
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (c) => category = c!,
                ),
              ],
              TextFormField(
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount in rupees',
                  prefixText: '₹ ',
                ),
                onChanged: (s) => value = s,
                validator: (s) => parseMoney(value) == null
                    ? 'Use a positive amount with up to two decimals'
                    : null,
              ),
              const SizedBox(height: 22),
              FilledButton(
                onPressed: () {
                  if (form.currentState!.validate()) Navigator.pop(ctx, true);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || accepted != true) return;
    setState(() {
      if (budget) {
        day.budget = parseMoney(value)!;
      } else {
        day.manual.add(
          Entry(merchant, category, 'Manual', -parseMoney(value)!),
        );
      }
    });
  }

  Widget card() => Container(
    decoration: BoxDecoration(
      color: jade,
      borderRadius: BorderRadius.circular(24),
    ),
    clipBehavior: Clip.antiAlias,
    child: CustomPaint(
      painter: Waves(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
        child: DefaultTextStyle(
          style: const TextStyle(color: Colors.white, fontSize: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Estimated balance')),
                  IconButton(
                    color: Colors.white,
                    tooltip: hidden ? 'Show amounts' : 'Hide amounts',
                    onPressed: () => setState(() => hidden = !hidden),
                    icon: Icon(
                      hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 21,
                    ),
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  amount(day.balance),
                  style: const TextStyle(
                    fontSize: 42,
                    letterSpacing: -1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Text(
                'Sample day   ·   ${sample[day.stage].time} IST',
                style: const TextStyle(color: Color(0xffd2eadc), fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget budget() {
    final left = day.remaining;
    return Column(
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: () => edit(true),
              label: const Text('Daily budget'),
              icon: const Icon(Icons.edit_outlined, size: 16),
            ),
            Expanded(
              child: Text(
                '${amount(left.abs())} ${left < 0 ? "over" : "left"}',
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: left < 0 ? const Color(0xff9c4024) : jade,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        if (!hidden)
          LinearProgressIndicator(
            value: (day.spent / day.budget).clamp(0, 1),
            minHeight: 7,
            borderRadius: BorderRadius.circular(5),
            color: left < 0 ? const Color(0xffbd613e) : const Color(0xff217365),
            backgroundColor: const Color(0xffe6ebe4),
          ),
        line('${amount(day.spent)} spent', 'of ${amount(day.budget)}'),
      ],
    );
  }

  Widget transaction(Entry e) {
    final (icon, color) = switch (e.category) {
      'Dining' => (Icons.local_cafe_outlined, 0xfff7e5ce),
      'Groceries' => (Icons.shopping_basket_outlined, 0xffffe481),
      'Income' => (Icons.south_west, 0xffc7efdb),
      'Transport' => (Icons.directions_car_outlined, 0xffdce9f8),
      _ => (Icons.shopping_bag_outlined, 0xffe6e2f6),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Color(color),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: ink, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.merchant,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${e.category} · ${e.time}',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,

            child: FittedBox(
              alignment: Alignment.centerRight,
              fit: BoxFit.scaleDown,
              child: Text(
                (e.paise > 0 && !hidden ? '+' : '') + amount(e.paise),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            key: ValueKey(tab),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: ink,
                    foregroundColor: Colors.white,
                    child: Text('G'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          day.stage < 2
                              ? 'Good morning,'
                              : day.stage == 2
                              ? 'Good afternoon,'
                              : 'Good evening,',
                          style: const TextStyle(color: muted),
                        ),
                        const Text(
                          'Garvita',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => edit(false),
                    icon: const Icon(Icons.add),
                    label: const Text('Expense'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (tab == 0)
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const Journal()),
                  ),
                  icon: const Icon(Icons.lock_outline, size: 17),
                  label: const Text('Open my journal'),
                ),
              if (tab == 0) ...[
                card(),
                const SizedBox(height: 8),
                budget(),
                const SizedBox(height: 12),
                const Text(
                  'Explore a sample day',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 5,
                  children: [
                    for (int i = 0; i < 4; i++)
                      ChoiceChip(
                        label: Text(
                          times[i],
                          style: const TextStyle(fontSize: 12),
                        ),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 3),
                        showCheckmark: false,
                        selectedColor: const Color(0xffc9edda),
                        selected: day.stage == i,
                        onSelected: (_) => setState(() => day.stage = i),
                      ),
                  ],
                ),
              ],
              if (tab < 2) ...[
                title(tab == 0 ? 'Latest activity' : 'All activity'),
                for (final e in day.entries.reversed.take(
                  tab == 0 ? 4 : day.entries.length,
                ))
                  transaction(e),
                if (tab == 1 && day.manual.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => day.manual.removeLast()),
                    child: const Text('Undo last manual expense'),
                  ),
              ],
              if (tab == 2) ...[
                title('Spending by category'),
                budget(),
                if (day.spent == 0) const Text('No spending yet.'),
                for (final pair in day.categories.entries) ...[
                  line(pair.key, amount(pair.value)),
                  if (!hidden)
                    LinearProgressIndicator(value: pair.value / day.spent),
                  const SizedBox(height: 14),
                ],
              ],
              if (tab == 3) ...[
                title('Morning briefing'),
                line('After salary', amount(sample.first.paise)),
                line('Planned spending', amount(day.budget)),
                title(day.stage == 3 ? 'Evening recap' : 'Day so far'),
                for (final e in day.entries.where((e) => e.paise < 0))
                  line(e.merchant, amount(-e.paise)),
                const Divider(),
                line('Total spent', amount(day.spent)),
                line('Estimated balance', amount(day.balance)),
                budget(),
              ],
              const SizedBox(height: 15),
              const Divider(),
              const Text(
                'Demo only · No bank connected. Manual entries apply to all sample times and clear on reload.',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              if (tab != 0)
                TextButton(
                  onPressed: () => setState(() => hidden = !hidden),
                  child: Text(hidden ? 'Show amounts' : 'Hide amounts'),
                ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      height: 70,
      backgroundColor: paper,
      indicatorColor: const Color(0xffceeade),
      selectedIndex: tab,
      onDestinationSelected: (i) => setState(() => tab = i),
      destinations: [
        for (int i = 0; i < 4; i++)
          NavigationDestination(
            icon: Icon(
              [
                Icons.home_outlined,
                Icons.receipt_long_outlined,
                Icons.bar_chart_rounded,
                Icons.nights_stay_outlined,
              ][i],
            ),
            label: titles[i],
          ),
      ],
    ),
  );
}

class Waves extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..color = const Color(0x559ce9bb)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    final w = size.width, h = size.height;
    for (int i = 0; i < 40; i++) {
      final t = i / 40;
      canvas.drawPath(
        Path()
          ..moveTo(w * (.25 + .46 * t), h + 10)
          ..cubicTo(
            w * (1.1 - .24 * t),
            h * .57,
            w * (.55 + .5 * t),
            h * .2,
            w * (.77 + .2 * t),
            -10,
          ),
        brush,
      );
    }
  }

  @override
  bool shouldRepaint(Waves old) => false;
}
