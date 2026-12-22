import 'dart:io';

import '../lib/backup.dart';

Future<void> main(List<String> args) async {
  final data = await File(args.single).readAsString();
  final b = await Backup.read(data, stdin.readLineSync()!);
  final entry = b.items.single;
  if (entry.amount != -12550 ||
      entry.category != 'Dining' ||
      entry.name != 'Test Coffee')
    throw StateError('Sample differs');
  print('Exported sample recovered exactly.');
}
