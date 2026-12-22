import 'dart:convert';

import 'book.dart';
import 'vault.dart';

class Backup {
  static const limit = 5242880;
  static void validate(String input) {
    if (input.length > limit) throw const FormatException();
    final map = jsonDecode(input);
    if (map is! Map ||
        map['version'] != 1 ||
        map['salt'] is! String ||
        map['data'] is! String ||
        base64Decode(map['salt']).length != 16 ||
        base64Decode(map['data']).length < 28)
      throw const FormatException();
  }

  static Future<Book> read(String input, String password) async {
    validate(input);
    final key = await Vault.derive(password, input);
    final book = await key.open(input);
    checkBook(book);
    return book;
  }

  static void checkBook(Book book) {
    final ids = <String>{};
    const choices = {
      'Income',
      'Refund',
      'Dining',
      'Groceries',
      'Shopping',
      'Transport',
      'Bills',
      'Other',
    };
    for (final e in book.items) {
      if (e.id.isEmpty ||
          !ids.add(e.id) ||
          e.name.trim().isEmpty ||
          e.name.length > 96 ||
          !choices.contains(e.category) ||
          e.amount == 0 ||
          e.amount.abs() > 9999999999 ||
          (e.amount > 0) !=
              (e.category == 'Income' || e.category == 'Refund') ||
          e.day.compareTo('2000-01-01') < 0 ||
          e.day.length != 10)
        throw const FormatException();
    }
    for (final e in book.goals.entries) {
      if (!RegExp(r'^[0-9]{4}-(0[1-9]|1[0-2])$').hasMatch(e.key) ||
          e.value <= 0 ||
          e.value > 9999999999)
        throw const FormatException();
    }
    for (final e in book.budgets.entries) {
      if (e.value <= 0 ||
          e.value > 9999999999 ||
          e.key.length != 10 ||
          istDay(istInstant(e.key, 0, 0)) != e.key)
        throw const FormatException();
    }
  }
}
