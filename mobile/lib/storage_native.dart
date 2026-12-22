import 'package:flutter/services.dart';

class LocalStore {
  static const channel = MethodChannel('dev.kivo/journal');
  Future<String?> getString(String slot) =>
      channel.invokeMethod<String>('load');
  Future<void> setString(String slot, String value) =>
      channel.invokeMethod<void>('save', value);
}
