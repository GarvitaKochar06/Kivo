// Strict local CSV reader. No banking credentials or remote calls.
const statementExample = '''Date,Description,Reference No,Debit,Credit,Balance
01/04/2026,Salary,sample01,,"1,00,000.00","1,00,000.00"
01/04/2026,Coffee House,sample02,250.00,,"99,750.00"
01/04/2026,Blinkit,sample03,650.00,,"99,100.00"
01/04/2026,Amazon,sample04,"1,200.00",,"97,900.00"''';

List<String> parseLine(String line) {
  final fields = <String>[];
  final pattern = RegExp(r'(?:"((?:[^"]|"")*)"|([^",]*))(?:,|$)');
  var pos = 0;
  while (pos < line.length) {
    final m = pattern.matchAsPrefix(line, pos);
    if (m == null || m.end == pos)
      throw const FormatException('Invalid CSV quotation.');
    fields.add((m[1] ?? m[2]!).replaceAll('""', '"').trim());
    pos = m.end;
  }
  if (line.endsWith(',')) fields.add('');
  return fields;
}

String decimal(String text) {
  if (text.isEmpty || text == '-') return '';
  if (!RegExp(
    r'^(?:\d+|\d{1,3}(?:,\d{3})+|\d{1,2}(?:,\d{2})+,\d{3})(?:\.\d{1,2})?$',
  ).hasMatch(text)) {
    throw const FormatException(
      'Use positive debit and credit amounts. Quote numbers containing commas.',
    );
  }
  final v = text.replaceAll(',', '');
  return RegExp(r'^0+(?:\.0+)?$').hasMatch(v) ? '' : v;
}

List<List<String>> readRows(String csv) {
  if (csv.length > 100000)
    throw const FormatException('Maximum 100,000 characters.');
  final rows = csv.replaceFirst('\uFEFF', '').trim().split(RegExp(r'\r?\n'));
  if (rows.length < 2 || rows.length > 501)
    throw const FormatException('Use 1–500 transaction rows.');
  final header = parseLine(rows.first)
      .map((s) => s.toLowerCase().replaceAll(RegExp('[^a-z]'), ''))
      .toList();
  int col(List<String> names, {bool required = true}) {
    final matches = [
      for (int i = 0; i < header.length; i++)
        if (names.contains(header[i])) i,
    ];
    if (matches.length > 1 || required && matches.isEmpty)
      throw FormatException('Expected one ${names.first} column.');
    return matches.isEmpty ? -1 : matches.first;
  }

  final date = col(['date', 'txndate', 'transactiondate']);
  final merchant = col(['merchant', 'narration', 'description', 'particulars']);
  final ref = col([
    'reference',
    'referenceno',
    'refno',
    'transactionid',
    'utr',
    'chqrefno',
  ]);
  final time = col(['time', 'transactiontime'], required: false);
  final amount = col(['amount'], required: false);
  final debit = col([
    'debit',
    'withdrawal',
    'withdrawalamt',
    'debitamount',
  ], required: amount < 0);
  final credit = col([
    'credit',
    'deposit',
    'depositamt',
    'creditamount',
  ], required: amount < 0);
  if (amount >= 0 &&
      (debit >= 0 ||
          credit >= 0 ||
          header.any(
            (h) => ['drcr', 'crdr', 'type', 'transactiontype'].contains(h),
          )))
    throw const FormatException(
      'Use signed amount or separate debit and credit columns.',
    );
  final out = <List<String>>[];
  for (int i = 1; i < rows.length; i++) {
    final r = parseLine(rows[i]);
    if (r.length != header.length)
      throw FormatException('Column count mismatch on line ${i + 1}.');
    final parts = RegExp(r'^(\d\d)[/-](\d\d)[/-](\d{4})$').firstMatch(r[date]);
    final day = parts == null ? r[date] : '${parts[3]}-${parts[2]}-${parts[1]}';
    String value;
    if (amount < 0) {
      final d = decimal(r[debit]), c = decimal(r[credit]);
      if (d.isEmpty == c.isEmpty)
        throw FormatException('Expected one debit or credit on line ${i + 1}.');
      value = d.isEmpty ? c : '-$d';
    } else {
      final raw = r[amount];
      value =
          (raw.startsWith('-') ? '-' : '') +
          decimal(raw.replaceFirst(RegExp(r'^[+-]'), ''));
    }
    out.add([r[ref], day, time < 0 ? '00:00' : r[time], r[merchant], value]);
  }
  return out;
}
