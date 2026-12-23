import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';

import 'journal.dart';
import 'ledger.dart';
import 'storage_native.dart' if (dart.library.js_interop) 'storage_web.dart';
import 'statements.dart';

class DemoBank {
  bool linked = false;
  int cursor = -1;
  DateTime? synced;
  List<Entry> get entries => sample.take(cursor + 1).toList();
  int get balance => entries.fold(0, (sum, row) => sum + row.paise);
  void link() {
    linked = true;
  }

  void sync(int stage) {
    if (!linked) throw StateError('Consent required');
    if (stage < 0 || stage >= sample.length)
      throw RangeError.range(stage, 0, sample.length - 1);
    if (stage > cursor) cursor = stage;
    synced = DateTime.now().toUtc().add(const Duration(minutes: 330));
  }

  void disconnect() {
    linked = false;
    cursor = -1;
    synced = null;
  }
}

class Banking extends StatefulWidget {
  final DemoBank bank;
  final bool hidden;
  const Banking({super.key, required this.bank, required this.hidden});
  @override
  State<Banking> createState() => _BankingState();
}

class _BankingState extends State<Banking> {
  DemoBank get bank => widget.bank;
  bool consent = false;
  bool busy = false;
  String error = '';
  String money(int n) => widget.hidden ? '••••' : inr(n);
  Future<void> load({bool example = false, bool history = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final content = history
          ? await rootBundle.loadString("assets/forecast-sample.csv")
          : example
          ? statementExample
          : await LocalStore().pickFile(csv: true);
      if (!mounted || content == null) return;
      readRows(content);
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => Journal(initialCsv: content)),
      );
    } on FormatException catch (e) {
      if (mounted)
        setState(
          () => error = e.message.isEmpty
              ? 'Invalid CSV. Check the format and file size.'
              : e.message,
        );
    } catch (_) {
      if (mounted)
        setState(() => error = 'Could not read the file. Use a UTF-8 CSV.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Banking')),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Bank connections',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 25,
                  letterSpacing: -.7,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore a simulated connection or import a sample statement. No bank login or live balance is available.',
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.account_balance_outlined,
                            color: Color(0xff792f48),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Spendex Test Bank',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          Text(
                            'DEMO',
                            style: TextStyle(
                              color: Color(0xff792f48),
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 30),
                      if (!bank.linked) ...[
                        const Text('Savings  •••• 0426'),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                            'Allow read-only access to the sample balance and four demo transactions for this session.',
                            style: TextStyle(fontSize: 14),
                          ),
                          value: consent,
                          onChanged: (v) =>
                              setState(() => consent = v ?? false),
                        ),
                        FilledButton(
                          onPressed: consent
                              ? () => setState(() {
                                  bank.link();
                                  bank.sync(0);
                                })
                              : null,
                          child: const Text('Connect demo account'),
                        ),
                      ] else ...[
                        const Text('Simulated balance'),
                        Text(
                          money(bank.balance),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Last demo sync  ·  ${bank.synced!.toIso8601String().substring(11, 19)} IST',
                        ),
                        for (final e in bank.entries.reversed)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(e.merchant),
                            subtitle: Text(e.time),
                            trailing: Text(money(e.paise)),
                          ),
                        FilledButton(
                          onPressed: () => setState(
                            () => bank.sync(
                              bank.cursor < 3 ? bank.cursor + 1 : 3,
                            ),
                          ),
                          child: Text(
                            bank.cursor == 3
                                ? 'Refresh demo'
                                : 'Sync next purchase',
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            bank.disconnect();
                            consent = false;
                          }),
                          child: const Text('Disconnect and clear preview'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Import a statement',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Use synthetic CSV only. Select a file, unlock your local journal and review the rows before saving. Nothing is uploaded.',
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: busy ? null : () => load(),
                icon: const Icon(Icons.upload_file_outlined),
                label: const Text('Choose CSV file'),
              ),
              TextButton(
                onPressed: busy ? null : () => load(example: true),
                child: const Text('Try a sample statement'),
              ),
              OutlinedButton.icon(
                onPressed: busy ? null : () => load(history: true),
                icon: const Icon(Icons.date_range_outlined),
                label: const Text('Try 61 days of entries'),
              ),
              const Text(
                '93 synthetic entries through 30 April 2026. Use an empty test journal. After import, open 7-day spending for the forecast.',
              ),

              if (error.isNotEmpty)
                Text(error, style: const TextStyle(color: Colors.red)),
              const ExpansionTile(
                title: Text('Supported columns'),
                tilePadding: EdgeInsets.zero,
                children: [
                  Text(
                    'Use Date, Description, Reference No, Debit, Credit. Or use reference,date,time,merchant,amount with negative expenses. Dates can be DD/MM/YYYY or YYYY-MM-DD. Missing times use 00:00 IST. Include unique references. Up to 500 rows, 100,000 characters. Balances are calculated from entries. Credits count as income. Exclude transfers and refunds.',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> importStatement(BuildContext context) async {
  try {
    final content = await LocalStore().pickFile(csv: true);
    if (content == null || !context.mounted) return;
    readRows(content);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Journal(initialCsv: content)),
    );
  } catch (e) {
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is FormatException ? e.message : 'Choose a valid UTF-8 CSV file.',
          ),
        ),
      );
  }
}
