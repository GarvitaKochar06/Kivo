import 'package:flutter/material.dart';

import 'book.dart';
import 'imports.dart';
import 'ledger.dart';

class ImportDialog extends StatefulWidget {
  final String? initialCsv;
  final Book book;
  final String today;
  final bool hidden;
  const ImportDialog({
    super.key,
    this.initialCsv,
    required this.book,
    required this.today,
    required this.hidden,
  });
  @override
  State<ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<ImportDialog> {
  final source = TextEditingController();
  @override
  void initState() {
    super.initState();
    if (widget.initialCsv != null) {
      source.text = widget.initialCsv!;
      preview();
    }
  }

  String error = '';
  ImportBatch? batch;
  @override
  void dispose() {
    source.dispose();
    super.dispose();
  }

  void preview() {
    try {
      final next = ImportBatch(widget.book, source.text, widget.today);
      setState(() {
        batch = next;
        error = '';
      });
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = batch;
    return AlertDialog(
      title: Text(current == null ? 'Import sample CSV' : 'Review entries'),
      content: SizedBox(
        width: 410,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (current == null) ...[
                const Text(
                  'Sample rows only. Use signed amounts or separate Debit and Credit columns. Missing times use midnight IST. Exclude transfers. Credits start as income. Edit refunds after import.',
                ),
                TextButton.icon(
                  icon: const Icon(Icons.table_rows_outlined),
                  onPressed: () => setState(() {
                    source.text = exampleCsv;
                    error = '';
                  }),
                  label: const Text('Load example'),
                ),
                TextField(
                  controller: source,
                  minLines: 4,
                  maxLines: 9,
                  maxLength: 100000,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'reference,date,time,merchant,amount',
                  ),
                ),
                if (error.isNotEmpty)
                  Text(error, style: const TextStyle(color: Colors.red)),
              ] else ...[
                Text(
                  '${current.added.length} new · ${current.duplicates} duplicates skipped',
                ),
                const Text(
                  'Check dates and amounts. Credits count as income. Tap an entry after import to edit its category.',
                ),
                for (final row in current.added) ...[
                  const Divider(),
                  Text(
                    row.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('${row.day}  ·  ${row.clock}'),
                  Text(
                    '${row.category}    ${widget.hidden ? "••••" : inr(row.amount)}',
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        if (current == null)
          FilledButton(onPressed: preview, child: const Text('Review'))
        else ...[
          TextButton(
            onPressed: () => setState(() => batch = null),
            child: const Text('Back'),
          ),
          FilledButton(
            onPressed: current.added.isEmpty
                ? null
                : () => Navigator.pop(context, current),
            child: const Text('Import'),
          ),
        ],
      ],
    );
  }
}
