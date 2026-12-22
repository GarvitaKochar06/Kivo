import 'package:flutter/material.dart';

import 'ledger.dart';
import 'banking.dart';
import 'journal.dart';

const jade = Color(0xff5945bd),
    ink = Color(0xff211e38),
    muted = Color(0xff716e82),
    paper = Color(0xfff7f6fa);
void main() => runApp(const Kivo());

class Kivo extends StatelessWidget {
  const Kivo({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Kivo • Sample day',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: jade).copyWith(
        primary: jade,
        onSurface: ink,
        surface: Colors.white,
        outline: const Color(0xffd7d2e5),
      ),
      scaffoldBackgroundColor: paper,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xffebe9f1)),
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
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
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
      color: const Color(0xff0b2050),
      borderRadius: BorderRadius.circular(26),
    ),
    clipBehavior: Clip.antiAlias,
    child: CustomPaint(
      painter: Vista(day.stage),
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
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0x44231d49),
                    ),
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
                    fontSize: 44,
                    letterSpacing: -1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Text(
                'Demo    /       ${sample[day.stage].time} IST',
                style: const TextStyle(color: Color(0xffd4e6ff), fontSize: 13),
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
            color: left < 0 ? const Color(0xffbd613e) : const Color(0xff7760df),
            backgroundColor: const Color(0xffeeeafa),
          ),
        line('${amount(day.spent)} spent', 'of ${amount(day.budget)}'),
      ],
    );
  }

  Widget transaction(Entry e) {
    final (icon, color) = switch (e.category) {
      'Dining' => (Icons.local_cafe_outlined, 0xffffecd8),
      'Groceries' => (Icons.shopping_basket_outlined, 0xffffe481),
      'Income' => (Icons.south_west, 0xffd2f6ea),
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

  static const icons = [
    Icons.home_outlined,
    Icons.receipt_long_outlined,
    Icons.bar_chart_rounded,
    Icons.nights_stay_outlined,
  ];
  Widget brand() => const Row(
    children: [
      Icon(Icons.landscape_rounded, color: jade, size: 33),
      SizedBox(width: 6),
      Text(
        'kivo',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.6,
        ),
      ),
    ],
  );
  Widget journal() => TextButton.icon(
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Journal()),
    ),
    icon: const Icon(Icons.lock_outline, size: 17),
    label: const FittedBox(
      fit: BoxFit.scaleDown,
      child: Text('Open my journal'),
    ),
  );
  Widget panel(Widget child) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 16),
      child: child,
    ),
  );
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1020;
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tab == 0) ...[card(), const SizedBox(height: 16)],
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => edit(false),
                icon: const Icon(Icons.add, size: 19),
                label: const Text('Expense'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Banking(bank: bank, hidden: hidden),
                  ),
                ),
                icon: const Icon(Icons.account_balance_outlined, size: 18),
                label: const Text('Banking'),
              ),
            ),
          ],
        ),

        if (tab == 0) ...[
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: budget(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (int i = 0; i < 4; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: i == day.stage ? ink : Colors.white,
                        foregroundColor: i == day.stage ? Colors.white : muted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => setState(() => day.stage = i),
                      child: FittedBox(
                        child: Text(
                          times[i],
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              SizedBox(
                width: 210,
                child: Material(
                  color: Colors.white,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 32,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 14, bottom: 40),
                        child: brand(),
                      ),
                      for (int i = 0; i < 4; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            selected: i == tab,
                            selectedTileColor: const Color(0xffefebff),
                            leading: Icon(icons[i]),
                            title: Text(
                              titles[i],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () => setState(() => tab = i),
                          ),
                        ),
                      const SizedBox(height: 24),
                      const Divider(),
                      journal(),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1120 : 600),
                  child: ListView(
                    key: ValueKey(tab),
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 36 : 18,
                      vertical: wide ? 38 : 12,
                    ),
                    children: [
                      if (!wide)
                        Row(
                          children: [
                            brand(),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: journal(),
                              ),
                            ),
                          ],
                        ),
                      SizedBox(height: wide ? 0 : 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tab == 0 ? 'Hello, Garvita' : titles[tab],
                              style: TextStyle(
                                fontSize: wide ? 34 : 25,
                                letterSpacing: -1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Chip(
                            avatar: Icon(Icons.circle, size: 9, color: jade),
                            label: Text('Demo', style: TextStyle(fontSize: 12)),
                            side: BorderSide.none,
                            backgroundColor: Color(0xffebe7fa),
                          ),
                        ],
                      ),
                      SizedBox(height: wide ? 26 : 14),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 11, child: summary),
                            const SizedBox(width: 24),
                            Expanded(flex: 10, child: panel(details)),
                          ],
                        )
                      else ...[
                        summary,
                        const SizedBox(height: 16),
                        panel(details),
                      ],
                      const SizedBox(height: 18),
                      const Text(
                        'Demo purchases reset on reload. Save entries in your journal.',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      const SizedBox(height: 20),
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
              height: 70,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xffebe6ff),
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
}

class Vista extends CustomPainter {
  final int stage;
  Vista(this.stage);
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color([0xff7979d9, 0xff548ad5, 0xff8667cc, 0xff302863][stage]),
          Color([0xffffc7b1, 0xffa9e2ee, 0xffffa893, 0xffb17abc][stage]),
          const Color(0xffffd399),
        ],
      ).createShader(Offset.zero & size);
    c.drawRect(Offset.zero & size, sky);
    final sun = Offset(w * .79, h * [.49, .34, .39, .27][stage]);
    for (final radius in [44.0, 34.0, 25.0]) {
      c.drawCircle(
        sun,
        radius,
        Paint()
          ..color = radius == 25
              ? const Color(0xffffedca)
              : const Color(0x20fff1d8),
      );
    }
    void ridge(int color, List<double> ys) {
      final path = Path()..moveTo(0, h);
      for (int i = 0; i < ys.length; i++) {
        path.lineTo(w * i / (ys.length - 1), h * ys[i]);
      }
      c.drawPath(
        path
          ..lineTo(w, h)
          ..close(),
        Paint()..color = Color(color),
      );
    }

    ridge(0xffa477ae, [
      .25,
      .38,
      .34,
      .42,
      .51,
      .5,
      .53,
      .48,
      .56,
      .46,
      .49,
      .55,
      .43,
      .39,
      .31,
    ]);
    ridge(0xff725899, [
      .51,
      .47,
      .5,
      .62,
      .58,
      .63,
      .55,
      .62,
      .68,
      .61,
      .62,
      .54,
      .51,
      .42,
    ]);
    ridge(0xff473c79, [
      .42,
      .54,
      .61,
      .65,
      .62,
      .7,
      .72,
      .76,
      .81,
      .75,
      .74,
      .67,
      .6,
      .58,
    ]);
    ridge(0xff272554, [.6, .62, .75, .72, .81, .89, .92, .84, .78, .73]);
    for (int i = 0; i < 45; i++) {
      final x = w * (1 - i / 150),
          y = h * (.76 + i / 230),
          r = (8 + (i * 17) % 29) * (1 - i / 60);
      c.drawPath(
        Path()
          ..moveTo(x, y - r)
          ..lineTo(x - r * .24, y + 3)
          ..lineTo(x + r * .24, y + 3)
          ..close(),
        Paint()..color = const Color(0xff272554),
      );
    }
    c.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xff201e49), Color(0xbb302459), Color(0x00252351)],
          stops: [0, .37, .76],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(Vista old) => old.stage != stage;
}
