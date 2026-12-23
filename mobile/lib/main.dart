import 'receipt.dart';
import 'lab.dart';

import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import 'ledger.dart';
import 'book.dart';
import 'planner.dart';
import 'banking.dart';
import 'journal.dart';

const jade = Color(0xff792f48),
    ink = Color(0xff241f26),
    muted = Color(0xff706567),
    paper = Color(0xfff6f3ee);
const reserve = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xff19191f), Color(0xff32232f), Color(0xff6d2d40)],
  stops: [0, .59, 1],
);

class Engraving extends CustomPainter {
  const Engraving();
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    c.save();
    c.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16)),
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .75
      ..shader = const LinearGradient(
        colors: [Color(0x00f7cb85), Color(0x90f7cb85)],
        stops: [.47, 1],
      ).createShader(Offset.zero & size);
    c.translate(w * .95, h * .44);
    for (int i = 0; i < 42; i++) {
      c.rotate(.048);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(h * .18, 0),
          width: h * 1.27,
          height: h * .51,
        ),
        pen,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(Engraving old) => false;
}

class Crest extends CustomPainter {
  const Crest();
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 100),
        const Radius.circular(24),
      ),
      Paint()..color = const Color(0xff431c31),
    );
    c.drawPath(
      Path()
        ..moveTo(77, 21)
        ..lineTo(45, 21)
        ..cubicTo(20, 21, 15, 50, 40, 55)
        ..lineTo(54, 58)
        ..lineTo(64, 48)
        ..lineTo(43, 43)
        ..cubicTo(36, 41, 38, 33, 46, 33)
        ..lineTo(65, 33)
        ..close(),
      Paint()..color = const Color(0xffffe5ad),
    );
    c.drawPath(
      Path()
        ..moveTo(23, 79)
        ..lineTo(55, 79)
        ..cubicTo(80, 79, 85, 50, 60, 45)
        ..lineTo(46, 42)
        ..lineTo(36, 52)
        ..lineTo(57, 57)
        ..cubicTo(64, 59, 62, 67, 54, 67)
        ..lineTo(35, 67)
        ..close(),
      Paint()..color = const Color(0xffe3a85f),
    );
  }

  @override
  bool shouldRepaint(Crest old) => false;
}

void main() => runApp(const Spendex());

class Spendex extends StatelessWidget {
  const Spendex({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Spendex • Sample day',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: jade).copyWith(
        primary: jade,
        onSurface: ink,
        surface: Colors.white,
        outline: const Color(0xffd7cdc2),
      ),
      scaffoldBackgroundColor: paper,
      dividerColor: const Color(0xffe7dfd6),
      chipTheme: const ChipThemeData(
        backgroundColor: Color(0xfffaf5ed),
        side: BorderSide(color: Color(0xffe9ddca)),
        iconTheme: IconThemeData(color: jade, size: 17),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xffe7dfd6)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 19,
          color: ink,
          fontWeight: FontWeight.w800,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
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
  final bank = DemoBank();
  Map<String, int> demoGoals = {};
  Day day = Day();
  Widget plan() {
    final date = istDay(DateTime.now());
    final items = day.entries;
    final book = Book(
      [
        for (int i = 0; i < items.length; i++)
          RecordItem(
            'demo$i',
            items[i].merchant,
            items[i].category,
            items[i].paise,
            istInstant(date, 0, 0).millisecondsSinceEpoch + i,
          ),
      ],
      {date: day.budget},
      demoGoals,
    );
    return Planner(
      demo: true,
      book: book,
      date: date,
      onChange: (next) async {
        setState(() => demoGoals = next.goals);
      },
    );
  }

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
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -.6,
      ),
    ),
  );
  Future<void> edit(bool budget, [Entry? preset]) async {
    final form = GlobalKey<FormState>();
    String merchant = preset?.merchant ?? '',
        category = preset?.category ?? 'Dining',
        value = preset == null ? '' : (-preset.paise / 100).toStringAsFixed(2);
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
                  initialValue: merchant,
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
                initialValue: value,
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

  Widget total(String name, int value, IconData icon) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xfff4cb89), size: 16),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                name,
                style: const TextStyle(color: Color(0xffe7d6c4), fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            amount(value),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
  Widget card() => Container(
    decoration: BoxDecoration(
      gradient: reserve,
      boxShadow: const [
        BoxShadow(
          color: Color(0x24251a21),
          blurRadius: 18,
          offset: Offset(0, 7),
        ),
      ],
      borderRadius: BorderRadius.circular(15),
    ),
    child: CustomPaint(
      painter: const Engraving(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 18, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Estimated balance',
                    style: TextStyle(color: Color(0xfff6dfbc), fontSize: 15),
                  ),
                ),
                IconButton(
                  tooltip: hidden ? 'Show amounts' : 'Hide amounts',
                  color: Colors.white,
                  onPressed: () => setState(() {
                    preview.clear();
                    planned = null;
                    hidden = !hidden;
                  }),
                  icon: Icon(
                    hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount(day.balance),
                style: const TextStyle(
                  letterSpacing: -1.5,
                  fontFeatures: [FontFeature.tabularFigures()],
                  fontSize: 44,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const Divider(height: 35, color: Color(0xff695354)),
            Row(
              children: [
                total('Income', sample.first.paise, Icons.south_west),
                total('Spent', day.spent, Icons.north_east),
              ],
            ),
          ],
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
            color: left < 0 ? const Color(0xffbd613e) : const Color(0xffb18240),
            backgroundColor: const Color(0xffefe7dd),
          ),
        line('${amount(day.spent)} spent', 'of ${amount(day.budget)}'),
      ],
    );
  }

  Widget transaction(Entry e) {
    final (icon, color) = switch (e.category) {
      'Dining' => (Icons.local_cafe_outlined, 0xfff5dfcb),
      'Groceries' => (Icons.shopping_basket_outlined, 0xffeae1be),
      'Income' => (Icons.south_west, 0xffdcebe2),
      'Transport' => (Icons.directions_car_outlined, 0xffe1e0ef),
      _ => (Icons.shopping_bag_outlined, 0xfff1dce2),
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
              borderRadius: BorderRadius.circular(18),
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
                style: TextStyle(
                  color: e.paise > 0 ? const Color(0xff277057) : ink,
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

  static const icons = [
    Icons.home_outlined,
    Icons.receipt_long_outlined,
    Icons.bar_chart_rounded,
    Icons.nights_stay_outlined,
  ];

  final preview = TextEditingController();
  @override
  void dispose() {
    preview.dispose();
    super.dispose();
  }

  int? planned;
  static const palette = [
    Color(0xff872f50),
    Color(0xffd2a052),
    Color(0xff465879),
    Color(0xffb65b41),
    Color(0xff497467),
  ];
  Widget breakdown() {
    final data = day.categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final spent = day.spent;

    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title('Spending mix'),
          if (hidden)
            const Text('Show amounts to see the breakdown.')
          else if (spent == 0)
            const Text('Your first expense will appear here.')
          else
            LayoutBuilder(
              builder: (context, c) {
                final chart = SizedBox.square(
                  dimension: 126,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (int i = 0; i < data.length; i++)
                        Builder(
                          builder: (_) {
                            final rotation =
                                data
                                    .take(i)
                                    .fold<int>(0, (sum, e) => sum + e.value) /
                                spent;
                            return Positioned.fill(
                              child: Transform.rotate(
                                angle: rotation * 6.2831853,
                                child: CircularProgressIndicator(
                                  strokeWidth: 14,
                                  strokeCap: StrokeCap.butt,
                                  backgroundColor: Colors.transparent,
                                  color: palette[i % palette.length],
                                  value: data[i].value / spent,
                                ),
                              ),
                            );
                          },
                        ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Spent',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          SizedBox(
                            width: 89,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                amount(spent),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
                final legend = Column(
                  children: [
                    for (int i = 0; i < data.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: palette[i % palette.length],
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(data[i].key)),
                            Text(
                              '${(data[i].value * 100 / spent).round()}%',
                              style: const TextStyle(color: muted),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  amount(data[i].value),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
                return Padding(
                  padding: const EdgeInsets.fromLTRB(10, 18, 8, 12),
                  child: c.maxWidth < 410
                      ? Column(
                          children: [chart, const SizedBox(height: 20), legend],
                        )
                      : Row(
                          children: [
                            chart,
                            const SizedBox(width: 28),
                            Expanded(child: legend),
                          ],
                        ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget forecast() {
    final left = day.remaining - (planned ?? 0);
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title('Can I afford it?'),
          const Text(
            'Check a purchase against today’s budget without adding an expense.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 16),
          if (hidden)
            const Text('Show amounts to use the calculator.')
          else ...[
            TextField(
              key: const ValueKey('preview'),
              controller: preview,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Purchase amount',
                prefixText: '₹ ',
                errorText: planned == -1
                    ? 'Enter a positive amount with up to two decimals'
                    : null,
              ),
              onChanged: (v) => setState(
                () => planned = v.trim().isEmpty ? null : parseMoney(v) ?? -1,
              ),
            ),
            const SizedBox(height: 12),
            if (planned != null && planned! > 0) ...[
              Text(
                left < 0
                    ? 'Over budget by ${amount(-left)}'
                    : 'Budget after purchase: ${amount(left)}',
                style: TextStyle(
                  color: left < 0 ? const Color(0xffab402d) : jade,
                  fontWeight: FontWeight.w700,
                ),
              ),
              line('Balance after purchase', amount(day.balance - planned!)),
            ] else
              Text(
                'Daily budget: ${amount(day.budget)}',
                style: const TextStyle(color: muted),
              ),
          ],
        ],
      ),
    );
  }

  String query = '';
  void select(int i) => setState(() {
    preview.clear();
    planned = null;
    if (i != tab) query = '';
    tab = i;
  });
  void banking() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Banking(bank: bank, hidden: hidden),
    ),
  );
  Widget journal() => TextButton.icon(
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Journal()),
    ),
    icon: const Icon(Icons.lock_outline, size: 17),
    label: const FittedBox(fit: BoxFit.scaleDown, child: Text('My journal')),
  );
  Widget panel(Widget child) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      child: child,
    ),
  );
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 960;
    final rows = day.entries.reversed
        .where(
          (e) =>
              tab != 1 ||
              ('${e.merchant} ${e.category}').toLowerCase().contains(query),
        )
        .toList();
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: OutlinedButton.icon(
            onPressed: banking,
            icon: const Icon(Icons.account_balance_outlined, size: 18),
            label: const FittedBox(child: Text('Banking')),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: FilledButton.icon(
            onPressed: () => edit(false),
            icon: const Icon(Icons.add, size: 19),
            label: const FittedBox(child: Text('Expense')),
          ),
        ),
      ],
    );
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card(),
        const SizedBox(height: 16),
        if (tab != 2 && tab != 3) panel(budget()),
        const SizedBox(height: 14),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Sample day',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${sample[day.stage].time} IST',
              style: const TextStyle(color: muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Material(
          color: const Color(0xffede7de),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        backgroundColor: day.stage == i
                            ? Colors.white
                            : Colors.transparent,
                        foregroundColor: day.stage == i ? jade : muted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => setState(() => day.stage = i),
                      child: FittedBox(
                        child: Text(
                          times[i],
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tab < 2) ...[
          Row(
            children: [
              Expanded(
                child: title(tab == 0 ? 'Latest activity' : 'All activity'),
              ),
              if (tab == 0)
                TextButton(
                  onPressed: () => select(1),
                  child: const Text('View all'),
                ),
            ],
          ),
          if (tab == 1)
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search merchant or category',
              ),
              onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
            ),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Text('No matching transactions.'),
            ),

          for (final e in rows.take(tab == 0 ? 4 : day.entries.length)) ...[
            const Divider(height: 12, color: Color(0xffeee7df)),
            transaction(e),
          ],
          if (tab == 0) ...[
            const Divider(height: 28),
            const Text(
              'Quick expense',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final e in sample.skip(1))
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16),
                    label: Text('Add ${e.merchant}'),
                    onPressed: () => edit(false, e),
                  ),
              ],
            ),
          ],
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
            if (!hidden) LinearProgressIndicator(value: pair.value / day.spent),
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
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Material(
              color: Colors.white,
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1190),
                  height: wide ? 76 : 58,
                  padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16),
                  child: Row(
                    children: [
                      const CustomPaint(
                        size: Size.square(34),
                        painter: Crest(),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'Spendex',
                        style: TextStyle(
                          fontSize: wide ? 26 : 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                      if (wide) ...[
                        const SizedBox(width: 48),
                        for (int i = 0; i < 4; i++)
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              foregroundColor: i == tab ? jade : muted,
                              backgroundColor: i == tab
                                  ? const Color(0xfff4e4e7)
                                  : null,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => select(i),
                            child: Text(titles[i]),
                          ),
                      ],
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: journal(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xffe4dad1)),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1190 : 620),
                  child: ListView(
                    key: ValueKey(tab),
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 32 : 16,
                      vertical: wide ? 34 : 12,
                    ),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tab == 0 ? 'Overview' : titles[tab],
                                  style: TextStyle(
                                    fontSize: wide ? 35 : 25,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -.9,
                                  ),
                                ),
                                const Text(
                                  'Demo account  /  INR',
                                  style: TextStyle(color: muted, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          if (wide)
                            SizedBox(width: 270, child: actions)
                          else if (tab == 0)
                            IconButton(
                              tooltip: 'Import CSV',
                              onPressed: () => importStatement(context),
                              icon: const Icon(Icons.file_upload_outlined),
                            ),
                        ],
                      ),
                      if (!wide) ...[const SizedBox(height: 10), actions],
                      SizedBox(height: wide ? 26 : 14),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 9, child: summary),
                            const SizedBox(width: 24),
                            Expanded(flex: 12, child: panel(details)),
                          ],
                        )
                      else if (tab == 0) ...[
                        summary,
                        const SizedBox(height: 16),
                        panel(details),
                      ] else ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => setState(() {
                              preview.clear();
                              planned = null;
                              hidden = !hidden;
                            }),
                            child: Text(
                              hidden ? 'Show amounts' : 'Hide amounts',
                            ),
                          ),
                        ),
                        panel(details),
                      ],
                      if (tab == 0) ...[
                        const SizedBox(height: 20),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 9, child: forecast()),
                              const SizedBox(width: 24),
                              Expanded(flex: 12, child: breakdown()),
                            ],
                          )
                        else ...[
                          breakdown(),
                          const SizedBox(height: 16),
                          forecast(),
                        ],
                      ],
                      if (!hidden && tab == 2) ...[
                        const SizedBox(height: 18),
                        const Lab(),
                      ],
                      if (!hidden && (tab == 0 || tab == 2)) plan(),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Demo entries reset on reload. Use My journal to save records.',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              final draft = await readReceipt(context);
                              if (context.mounted && draft != null)
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => Journal(receipt: draft),
                                  ),
                                );
                            },
                            icon: const Icon(Icons.receipt_long_outlined),
                            label: const Text('Add receipt'),
                          ),
                          TextButton.icon(
                            onPressed: () => importStatement(context),
                            icon: const Icon(
                              Icons.file_upload_outlined,
                              size: 18,
                            ),
                            label: const Text('Import CSV'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              height: 66,
              indicatorColor: const Color(0xfff2dfe4),
              selectedIndex: tab,
              onDestinationSelected: select,
              destinations: [
                for (int i = 0; i < 4; i++)
                  NavigationDestination(icon: Icon(icons[i]), label: titles[i]),
              ],
            ),
    );
  }
}
