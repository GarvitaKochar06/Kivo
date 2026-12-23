import 'merge.dart';
import 'receipt.dart';

import 'dart:async';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

import 'checkins.dart';

import 'package:flutter/material.dart';

import 'storage_native.dart' if (dart.library.js_interop) 'storage_web.dart';

import 'book.dart';
import 'planner.dart';
import 'imports.dart';
import 'import_dialog.dart';
import 'backup.dart';
import 'ledger.dart';
import 'vault.dart';
import 'insights.dart';
import 'review.dart';
import 'main.dart' show jade, ink, muted, paper, Engraving, reserve;

class Journal extends StatefulWidget {
  final String? initialCsv;
  final ReceiptDraft? receipt;
  const Journal({super.key, this.receipt, this.initialCsv});
  @override
  State<Journal> createState() => _JournalState();
}

class _JournalState extends State<Journal> with WidgetsBindingObserver {
  final store = LocalStore();
  // Preserve the original browser storage key and Web Lock across the rename.
  static final slot =
      String.fromCharCodes(const [107, 105, 118, 111]) + '.journal.v1';
  String? saved, pendingBackup;
  Vault? vault;
  Book book = Book.empty();
  bool busy = true, hidden = false, failed = false;
  String date = istDay(DateTime.now()),
      today = istDay(DateTime.now()),
      error = '';
  final pass = TextEditingController(), confirm = TextEditingController();
  bool importAttempted = false;
  late Timer ticker;
  int generation = 0;
  String cash(int n) => hidden ? '••••' : inr(n);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ticker = Timer.periodic(const Duration(seconds: 20), (_) => roll());
    load();
  }

  void roll() {
    final now = istDay(DateTime.now());
    if (now != today && !busy && ModalRoute.of(context)?.isCurrent == true) {
      setState(() {
        if (date == today) date = now;
        today = now;
      });
    }
  }

  Future<void> load() async {
    try {
      saved = await store.getString(slot);
    } catch (_) {
      failed = true;
      error = 'Local storage unavailable. Check your browser settings.';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      if (vault != null ||
          busy ||
          pass.text.isNotEmpty ||
          confirm.text.isNotEmpty ||
          ModalRoute.of(context)?.isCurrent == false) {
        Navigator.of(context)
            .popUntil((route) => route == ModalRoute.of(context));
        lock();
      }
    }
    if (state == AppLifecycleState.resumed) roll();
  }

  @override
  void dispose() {
    ticker.cancel();
    WidgetsBinding.instance.removeObserver(this);
    pass.dispose();
    confirm.dispose();
    super.dispose();
  }

  void lock() {
    generation++;
    pendingBackup = null;
    pass.clear();
    confirm.clear();
    setState(() {
      vault = null;
      book = Book.empty();
      hidden = false;
      error = '';
      date = today;
    });
  }

  Future<void> unlock() async {
    if (busy || failed) return;
    final password = pass.text;
    if (saved == null &&
        (password.trim().length < 12 || password != confirm.text)) {
      setState(
        () => error =
            'Use at least 12 characters and repeat the same passphrase.',
      );
      return;
    }
    final epoch = generation;
    setState(() {
      busy = true;
      error = '';
    });
    pass.clear();
    confirm.clear();
    try {
      final key = await Vault.derive(password, saved);
      final data = saved == null ? Book.empty() : await key.open(saved!);
      if (!mounted || generation != epoch) return;
      if (saved == null) await persist(key, data);
      if (mounted && generation == epoch)
        setState(() {
          vault = key;
          book = data;
        });
    } catch (_) {
      if (mounted)
        setState(
          () => error = saved == null
              ? 'Could not create journal. Check available storage.'
              : 'Unable to unlock. Check the passphrase or reload this page.',
        );
    } finally {
      if (mounted) setState(() => busy = false);
      if (mounted && vault != null && pendingBackup != null) {
        final source = pendingBackup!;
        pendingBackup = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && vault != null && generation == epoch)
            reviewBackup(source);
        });
      } else if (mounted &&
          vault != null &&
          (widget.initialCsv != null || widget.receipt != null) &&
          !importAttempted) {
        importAttempted = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || vault == null) return;
          if (widget.receipt != null) {
            editor(draft: widget.receipt);
          } else {
            manage('Import sample CSV', csv: widget.initialCsv);
          }
        });
      }
    }
  }

  Future<void> persist(Vault key, Book data) async {
    final encrypted = await key.seal(data);
    if (encrypted.length > Backup.limit) throw StateError('Journal too large');
    await store.replace(slot, saved, encrypted);
    saved = encrypted;
  }

  Future<void> save(Book next) async {
    if (busy || vault == null) return;
    final epoch = generation;
    setState(() => busy = true);
    try {
      await persist(vault!, next);
      if (mounted && generation == epoch) setState(() => book = next);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Not saved. Check storage or reload if another tab made changes.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> chooseDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(date),
      firstDate: DateTime(2000),
      lastDate: DateTime.parse(today),
      currentDate: DateTime.parse(today),
    );
    if (mounted && picked != null && vault != null)
      setState(() => date = picked.toIso8601String().substring(0, 10));
  }

  String pretty(String key) {
    final d = DateTime.parse(key);
    return '${d.day} ${const ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][d.month - 1]} ${d.year}';
  }

  Future<void> editor({
    ReceiptDraft? draft,
    RecordItem? item,
    bool budget = false,
  }) async {
    if (busy) return;
    final initial =
        draft?.amount ??
        item?.amount.abs() ??
        (budget ? book.budgets[date] : null);
    String value = initial == null
        ? ''
        : '${initial ~/ 100}.${(initial % 100).toString().padLeft(2, "0")}';
    String name = draft?.name ?? item?.name ?? '',
        category = item?.category ?? 'Other';
    String? suggestion = draft == null ? null : suggest(book, name);
    final now = DateTime.now().toUtc().add(const Duration(minutes: 330));
    TimeOfDay time = TimeOfDay.fromDateTime(
      item?.instant.add(const Duration(minutes: 330)) ?? now,
    );
    final form = GlobalKey<FormState>();
    final result = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            22,
            0,
            22,
            MediaQuery.viewInsetsOf(ctx).bottom + 26,
          ),
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  budget
                      ? 'Daily budget'
                      : item == null
                      ? 'New transaction'
                      : 'Edit transaction',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                  ),
                ),
                if (draft != null)
                  const Text(
                    'Review the receipt details. Check the total and transaction date before saving.',
                  ),
                if (draft == null)
                  Text(pretty(date), style: const TextStyle(color: muted))
                else
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_month),
                    label: Text(pretty(date)),
                    onPressed: () async {
                      await chooseDay();
                      if (ctx.mounted) update(() {});
                    },
                  ),
                if (!budget) ...[
                  TextFormField(
                    initialValue: name,
                    maxLength: 48,
                    decoration: const InputDecoration(
                      labelText: 'Merchant or income source',
                    ),
                    onChanged: (v) => update(() {
                      name = v.trim();
                      suggestion = suggest(book, name);
                    }),
                    validator: (_) => name.isEmpty ? 'Enter a name' : null,
                  ),
                  if (suggestion != null &&
                      suggestion != category &&
                      category != 'Income' &&
                      category != 'Refund')
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ActionChip(
                        avatar: const Icon(
                          Icons.auto_awesome_outlined,
                          size: 16,
                        ),
                        label: Text('Use $suggestion'),
                        onPressed: () => update(() => category = suggestion!),
                      ),
                    ),
                  DropdownButtonFormField<String>(
                    key: ValueKey(category),
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: [
                      for (final c in [
                        'Income',
                        'Refund',
                        'Dining',
                        'Groceries',
                        'Shopping',
                        'Transport',
                        'Bills',
                        'Other',
                      ])
                        DropdownMenuItem(
                          value: c,
                          child: Text(
                            c == 'Income' || c == 'Refund' ? '+  $c' : '−  $c',
                          ),
                        ),
                    ],
                    onChanged: (v) => update(() => category = v!),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: Text('${time.format(ctx)} IST'),
                    onPressed: () async {
                      final choice = await showTimePicker(
                        context: ctx,
                        initialTime: time,
                      );
                      if (choice != null && ctx.mounted)
                        update(() => time = choice);
                    },
                  ),
                ],
                TextFormField(
                  initialValue: value,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹ ',
                  ),
                  onChanged: (v) => value = v,
                  validator: (_) => parseMoney(value) == null
                      ? 'Use a positive amount with up to two decimals'
                      : null,
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () {
                    if (form.currentState!.validate())
                      Navigator.pop(ctx, 'save');
                  },
                  child: const Text('Save'),
                ),
                if (item != null)
                  TextButton(
                    onPressed: () async {
                      final yes = await showDialog<bool>(
                        context: ctx,
                        builder: (d) => AlertDialog(
                          title: const Text('Remove this transaction?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(d, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(d, true),
                              child: const Text('Remove'),
                            ),
                          ],
                        ),
                      );
                      if (yes == true && ctx.mounted)
                        Navigator.pop(ctx, 'remove');
                    },
                    child: const Text(
                      'Remove transaction',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || result == null || vault == null) return;
    if (result == 'remove') {
      await save(book.changed(item!, remove: true));
      return;
    }
    final n = parseMoney(value)!;
    if (budget) {
      await save(book.withBudget(date, n));
      return;
    }
    final stamp = istInstant(date, time.hour, time.minute);
    final entry = RecordItem(
      item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name,
      category,
      category == 'Income' || category == 'Refund' ? n : -n,
      stamp.millisecondsSinceEpoch,
    );
    await save(book.changed(entry));
  }

  void alertUser(String msg) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> chooseBackup() async {
    if (busy || vault != null) return;
    pass.clear();
    confirm.clear();
    setState(() {
      pendingBackup = null;
      error = '';
    });
    try {
      final text = await store.pickFile();
      if (!mounted || text == null || vault != null) return;
      Backup.validate(text);
      setState(() => pendingBackup = text);
    } catch (_) {
      if (mounted)
        setState(() => error = 'Select a valid encrypted .spendex backup.');
    }
  }

  Future<void> reviewBackup(String source) async {
    final epoch = generation;
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const CredentialDialog(action: 'Verify backup'),
    );
    if (!mounted || password == null || epoch != generation) return;
    setState(() => busy = true);
    try {
      final other = await Backup.read(source, password);
      if (!mounted || epoch != generation) return;
      final preview = MergePreview(book, other);
      final skip = <String>{};
      final accept = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, update) => AlertDialog(
            title: const Text('Backup verified'),
            content: SizedBox(
              width: 450,
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    '${preview.unchanged} identical · ${preview.conflicts.length} conflicts. Local copies stay unchanged.',
                  ),
                  for (final conflict in preview.conflicts.take(5))
                    Text(conflict),
                  const Divider(),
                  Text(
                    '${preview.additions.length} new entries, ${preview.budgets.length} new budgets and ${preview.goals.length} new targets.',
                  ),
                  const Text(
                    'Review before merging. Older backups can bring back deleted entries. Different IDs can describe the same purchase.',
                  ),
                  for (final item in preview.additions)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: !skip.contains(item.id),
                      onChanged: (v) => update(() {
                        if (v == true) {
                          skip.remove(item.id);
                        } else {
                          skip.add(item.id);
                        }
                      }),
                      title: Text(item.name),
                      subtitle: Text('${item.day} · ${inr(item.amount)}'),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
              if (preview.count > skip.length)
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text('Merge ${preview.count - skip.length}'),
                ),
            ],
          ),
        ),
      );
      if (!mounted || epoch != generation || accept != true) return;
      final next = preview.apply(skip);
      Backup.checkBook(next);
      await persist(vault!, next);
      if (mounted && generation == epoch) {
        setState(() => book = next);
        alertUser(
          'Merge saved locally. Export a new backup to update your other device.',
        );
      }
    } catch (_) {
      if (mounted && generation == epoch)
        alertUser(
          'Could not verify or merge. Check the backup, passphrase and local storage.',
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> restore() async {
    if (saved != null || busy) return;
    pass.clear();
    confirm.clear();
    try {
      final source = await store.pickFile();
      if (!mounted || source == null || saved != null) return;
      Backup.validate(source);
      final epoch = generation;
      final password = await showDialog<String>(
        context: context,
        builder: (_) => const CredentialDialog(action: 'Restore backup'),
      );
      if (!mounted || password == null || generation != epoch) return;
      setState(() {
        busy = true;
        error = '';
      });
      final recovered = await Backup.read(source, password);
      if (!mounted || generation != epoch) return;
      final accept = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: const Text('Restore this journal?'),
          content: Text(
            '${recovered.items.length} transactions, ${recovered.goals.length} goals and ${recovered.budgets.length} daily budgets. Use the backup passphrase to unlock this copy.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Restore'),
            ),
          ],
        ),
      );
      if (!mounted || accept != true || generation != epoch) return;
      await store.replace(slot, null, source);
      saved = source;
      alertUser('Restored. Unlock with your backup passphrase.');
    } catch (_) {
      if (mounted)
        setState(
          () => error = 'Restore failed. Check the file, passphrase and available storage. Reload if another tab changed the journal.',
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> manage(String action, {String? csv}) async {
    if (vault == null || busy) return;
    final epoch = generation;
    if (action == 'Import sample CSV') {
      final added = await showDialog<ImportBatch>(
        context: context,
        builder: (_) => ImportDialog(
          book: book,
          today: today,
          hidden: hidden,
          initialCsv: csv,
        ),
      );
      if (added == null || !mounted || generation != epoch) return;
      final next = added.apply(book);
      await save(next);
      if (mounted && generation == epoch && identical(next, book))
        setState(() => date = added.added.last.day);
      return;
    }
    if (action == 'Daily reminders') {
      try {
        await reminderSettings(context);
      } catch (_) {
        alertUser('Could not update reminders.');
      }
      return;
    }
    if (action == 'Export encrypted backup') {
      try {
        final encrypted = saved!;
        if (encrypted.length > Backup.limit) throw const FormatException();
        await store.exportFile(
          encrypted,
          'Spendex-$today-${DateTime.now().millisecondsSinceEpoch}.spendex',
        );
      } catch (_) {
        alertUser('Could not export the backup.');
      }
      return;
    }
    final result = await showDialog<String>(
      context: context,
      builder: (_) => CredentialDialog(action: action),
    );
    if (!mounted || result == null || generation != epoch) return;
    setState(() => busy = true);
    try {
      final fields = result.split('\u0000');
      final old = await Vault.derive(fields.first, saved);
      await old.open(saved!);
      if (!mounted || generation != epoch) return;
      if (action == 'Erase local journal') {
        await store.replace(slot, saved, null);
        saved = null;
        if (mounted) lock();
        alertUser('Local journal erased. Backup files are unchanged.');
      } else {
        final replacement = await Vault.derive(fields.last, null);
        if (!mounted || generation != epoch) return;
        await persist(replacement, book);
        if (mounted) lock();
        alertUser('Passphrase changed. Unlock again and save a new backup.');
      }
    } catch (_) {
      alertUser('No changes saved. Check the current passphrase or reload.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget gate() => ListView(
    padding: const EdgeInsets.all(25),
    children: [
      const SizedBox(height: 22),
      const Align(
        alignment: Alignment.centerLeft,
        child: CircleAvatar(
          radius: 28,
          backgroundColor: jade,
          child: Icon(Icons.lock_outline, color: paper),
        ),
      ),
      const SizedBox(height: 26),
      Text(
        saved == null ? 'Create your journal' : 'Welcome back',
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w600,
          letterSpacing: -1,
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Local preview · No bank connected',
        style: TextStyle(color: jade, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 10),
      const Text(
        'Entries stay encrypted in this browser or app. Clearing storage or losing your passphrase means losing access. Use sample data while testing. Never enter a banking password or PIN.',
        style: TextStyle(height: 1.55, color: muted),
      ),
      const SizedBox(height: 22),
      for (final field in [pass, if (saved == null) confirm])
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextField(
            controller: field,
            enabled: !busy && !failed,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: field == pass
                  ? 'Journal passphrase'
                  : 'Repeat passphrase',
              helperText: field == pass && saved == null
                  ? 'At least 12 characters'
                  : null,
            ),
          ),
        ),
      if ((widget.initialCsv != null || widget.receipt != null) &&
          !importAttempted)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'Unlock or create your journal to review the selected import.',
            style: TextStyle(color: jade, fontWeight: FontWeight.w600),
          ),
        ),
      if (error.isNotEmpty)
        Text(error, style: const TextStyle(color: Colors.red)),
      FilledButton(
        onPressed: busy || failed ? null : unlock,
        child: Text(
          busy
              ? 'Working…'
              : saved == null
              ? 'Create journal'
              : 'Unlock',
        ),
      ),
      if (saved != null &&
          !failed &&
          widget.initialCsv == null &&
          widget.receipt == null) ...[
        if (pendingBackup != null)
          const Text(
            'File selected. Unlock this journal first, then verify the backup passphrase.',
          ),
        OutlinedButton.icon(
          onPressed: busy
              ? null
              : pendingBackup == null
              ? chooseBackup
              : () => setState(() => pendingBackup = null),
          icon: const Icon(Icons.cloud_download_outlined),
          label: Text(
            pendingBackup == null ? 'Verify or merge backup' : 'Cancel merge',
          ),
        ),
        const Text(
          'Choose an encrypted .spendex file from device storage or an available cloud drive. Sync is manual.',
        ),
      ],
      if (saved == null && !failed)
        OutlinedButton.icon(
          onPressed: busy ? null : restore,
          icon: const Icon(Icons.file_open_outlined),
          label: const Text('Restore backup'),
        ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Back to sample day'),
      ),
    ],
  );
  Widget body() {
    final snap = book.on(date);
    final left = (snap.budget ?? 0) - snap.spent;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Previous day',
              onPressed: date == '2000-01-01'
                  ? null
                  : () => setState(
                      () =>
                          date = DateTime.parse('${date}T00:00Z')
                              .subtract(const Duration(days: 1))
                              .toIso8601String()
                              .substring(0, 10),
                    ),
              icon: const Icon(Icons.chevron_left),
            ),
            TextButton.icon(
              onPressed: chooseDay,
              icon: const Icon(Icons.calendar_today_outlined, size: 17),
              label: Text('${today == date ? "Today · " : ""}${pretty(date)}'),
            ),
            IconButton(
              tooltip: 'Next day',
              onPressed: date.compareTo(today) >= 0
                  ? null
                  : () => setState(
                      () =>
                          date = DateTime.parse('${date}T00:00Z')
                              .add(const Duration(days: 1))
                              .toIso8601String()
                              .substring(0, 10),
                    ),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            gradient: reserve,
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: const Engraving(),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: DefaultTextStyle(
                style: const TextStyle(color: Colors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(child: Text('Recorded balance')),
                        IconButton(
                          tooltip: hidden ? 'Show amounts' : 'Hide amounts',
                          color: Colors.white,
                          onPressed: () => setState(() => hidden = !hidden),
                          icon: Icon(
                            hidden
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ],
                    ),
                    FittedBox(
                      child: Text(
                        cash(snap.balance),
                        style: const TextStyle(fontSize: 38, letterSpacing: -1),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('Opening   ${cash(snap.opening)}'),
                    const SizedBox(height: 6),
                    Text(
                      'Income   ${cash(snap.income)}     Spent   ${cash(snap.spent)}',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ListTile(
          contentPadding: EdgeInsets.zero,
          onTap: () => editor(budget: true),
          title: const Text('Daily budget'),
          trailing: const Icon(Icons.edit_outlined, size: 19),
          subtitle: Text(
            snap.budget == null
                ? 'Set a limit for this date'
                : '${cash(left.abs())} ${left < 0 ? "over" : "left"} of ${cash(snap.budget!)}',
          ),
        ),
        if (snap.budget != null && !hidden)
          LinearProgressIndicator(
            value: (snap.spent / snap.budget!).clamp(0, 1),
            color: left < 0 ? Colors.deepOrange : jade,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
          ),
        if (snap.refunds > 0)
          ListTile(
            title: const Text('Refunds received'),
            trailing: Text(cash(snap.refunds)),
          ),
        if (!hidden)
          Planner(key: ValueKey(date), book: book, date: date, onChange: save),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Daily briefing'),
          children: [
            ListTile(
              title: const Text('Opening balance'),
              trailing: Text(cash(snap.opening)),
            ),
            ListTile(
              title: const Text('Income recorded'),
              trailing: Text(cash(snap.income)),
            ),
            ListTile(
              title: const Text('Expenses'),
              trailing: Text(cash(snap.spent)),
            ),
            if (snap.categories.isNotEmpty)
              ListTile(
                title: const Text('Top category'),
                trailing: Text(
                  snap.categories.entries
                      .reduce((a, b) => a.value >= b.value ? a : b)
                      .key,
                ),
              ),
            ListTile(
              title: const Text('Current balance'),
              trailing: Text(cash(snap.balance)),
            ),
          ],
        ),
        WeekReview(book: book, date: date, cash: cash, hidden: hidden),
        const SizedBox(height: 22),
        const Text(
          'Transactions',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        if (snap.entries.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'No entries for this date. Add income or an expense below.',
              style: TextStyle(color: muted),
            ),
          ),
        for (final i in snap.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () => editor(item: i),
            leading: CircleAvatar(
              backgroundColor: i.amount > 0
                  ? const Color(0xffc7efdb)
                  : const Color(0xfff7e5ce),
              child: Icon(
                i.amount > 0 ? Icons.south_west : Icons.north_east,
                color: ink,
              ),
            ),
            title: Text(i.name),
            subtitle: Text('${i.category} · ${i.clock} IST'),
            trailing: Text(
              cash(i.amount),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        if (snap.categories.isNotEmpty) ...[
          const Divider(),
          const Text(
            'Spending by category',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          for (final cat in snap.categories.entries)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(cat.key),
              trailing: Text(cash(cat.value)),
            ),
        ],
        const Text(
          'Local preview · Entries and imports · IST',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My journal'),
      actions: [
        if (vault != null && !busy)
          PopupMenuButton<String>(
            tooltip: 'Journal settings',
            onSelected: manage,
            itemBuilder: (_) => [
              for (final label in [
                'Import sample CSV',
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
                  'Daily reminders',
                'Export encrypted backup',
                'Change passphrase',
                'Erase local journal',
              ])
                PopupMenuItem(value: label, child: Text(label)),
            ],
          ),
        if (vault != null)
          IconButton(
            onPressed: lock,
            tooltip: 'Lock journal',
            icon: const Icon(Icons.lock_outline),
          ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: busy
              ? const Center(child: CircularProgressIndicator())
              : vault == null
              ? gate()
              : body(),
        ),
      ),
    ),
    floatingActionButton: vault == null || busy
        ? null
        : FloatingActionButton.extended(
            backgroundColor: jade,
            foregroundColor: paper,
            onPressed: () => editor(),
            icon: const Icon(Icons.add),
            label: const Text('Add entry'),
          ),
  );
}

class CredentialDialog extends StatefulWidget {
  final String action;
  const CredentialDialog({super.key, required this.action});
  @override
  State<CredentialDialog> createState() => _CredentialDialogState();
}

class _CredentialDialogState extends State<CredentialDialog> {
  final fields = List.generate(3, (_) => TextEditingController());
  String warning = '';
  @override
  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final erase = widget.action == 'Erase local journal',
        rotate = widget.action == 'Change passphrase';
    final labels = erase
        ? ['Current passphrase', 'Type ERASE']
        : rotate
        ? ['Current passphrase', 'New passphrase', 'Repeat new passphrase']
        : ['Backup passphrase'];
    return AlertDialog(
      title: Text(widget.action),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              erase
                  ? 'All local entries, goals and budgets will be removed. This cannot be undone. Export first to keep a copy.'
                  : rotate
                  ? 'Use 12 or more characters. Older backups still need the old passphrase.'
                  : 'Enter the passphrase used when the file was created.',
            ),
            for (int i = 0; i < labels.length; i++)
              TextField(
                controller: fields[i],
                decoration: InputDecoration(labelText: labels[i]),
                obscureText: !erase || i == 0,
                enableSuggestions: false,
                autocorrect: false,
              ),
            if (warning.isNotEmpty)
              Text(warning, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final current = fields[0].text, next = fields[1].text;
            if (current.isEmpty ||
                current.contains('\u0000') ||
                next.contains('\u0000') ||
                (erase && next != 'ERASE') ||
                (rotate &&
                    (next.trim().length < 12 ||
                        next != fields[2].text ||
                        current == next))) {
              setState(
                () => warning = erase
                    ? 'Enter your passphrase and type ERASE.'
                    : rotate
                    ? 'Use a different passphrase and repeat it exactly.'
                    : 'Enter your passphrase.',
              );
              return;
            }
            Navigator.pop(context, rotate ? '$current\u0000$next' : current);
          },
          child: Text(erase ? 'Erase' : 'Continue'),
        ),
      ],
    );
  }
}
