import 'package:flutter/services.dart';

class LocalStore {
  static const channel = MethodChannel('dev.spendex/journal');
  Future<String?> getString(String slot) =>
      channel.invokeMethod<String>('load');
  Future<void> replace(String slot, String? before, String? next) =>
      channel.invokeMethod<void>('replace', {'before': before, 'next': next});
  Future<void> exportFile(String data, String name) =>
      channel.invokeMethod<void>('export', {'data': data, 'name': name});
  Future<String?> pickFile({bool csv = false}) =>
      channel.invokeMethod<String>('import');
}
