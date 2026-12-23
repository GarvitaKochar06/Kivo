import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

import 'ledger.dart';

class ReceiptDraft {
  final String name;
  final int? amount;
  ReceiptDraft(this.name, this.amount);
  factory ReceiptDraft.parse(String raw) {
    final lines = raw
        .split('\n')
        .map((s) => s.trim())
        .where((v) => v.isNotEmpty)
        .toList();
    String name = '';
    int? amount;
    int priority = 0;
    final pattern = RegExp(
      r'^(grand total|amount paid|total payable|net payable|amount due|total amount|total)\s*[:=\-]?\s*(?:inr|rs\.?|₹)?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)\s*(?:inr|/-)?$',
      caseSensitive: false,
    );
    for (final line in lines) {
      final m = pattern.firstMatch(line);
      if (m == null) {
        if (name.isEmpty &&
            line.length <= 48 &&
            RegExp(r'^[a-zA-Z\u0900-\u097F]').hasMatch(line) &&
            !RegExp(
              r'^(invoice|receipt|tax |gst|phone|date|bill |sub.?total|order|total)',
              caseSensitive: false,
            ).hasMatch(line))
          name = line;
        continue;
      }
      final rank = m[1]!.toLowerCase() == 'total' ? 1 : 2;
      if (rank >= priority) {
        final n = parseMoney(m[2]!.replaceAll(',', ''));
        if (n != null) {
          amount = n;
          priority = rank;
        }
      }
    }
    return ReceiptDraft(name, amount);
  }
}

Future<ReceiptDraft?> readReceipt(BuildContext context) async {
  String text = '';
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Add a receipt'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Use sample data only. Review the merchant, amount and date in your journal before saving.',
            ),
            const SizedBox(height: 14),
            TextField(
              maxLength: 5000,
              maxLines: 5,
              onChanged: (v) => text = v,
              decoration: const InputDecoration(
                labelText: 'Paste receipt text',
                hintText: 'Coffee House\nGrand total ₹250.00',
              ),
            ),
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
              OutlinedButton.icon(
                icon: const Icon(Icons.image_outlined),
                label: const Text('Read photo on device'),
                onPressed: () => Navigator.pop(ctx, 'photo'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'sample'),
              child: const Text('Try sample receipt'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, 'text'),
          child: const Text('Continue'),
        ),
      ],
    ),
  );
  if (choice == null || !context.mounted) return null;
  if (choice == 'sample')
    text = 'Coffee House\nSubtotal 230\nTax 20\nGrand total ₹250.00';
  if (choice == 'photo') {
    try {
      final result = await const MethodChannel('dev.spendex/journal')
          .invokeMethod<String>('receipt');
      if (result == null) return null;
      text = result;
    } catch (_) {
      text = '';
    }
  }
  if (text.trim().isEmpty) {
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No text found. Paste receipt text or try a clearer photo.',
          ),
        ),
      );
    return null;
  }
  return ReceiptDraft.parse(text);
}
