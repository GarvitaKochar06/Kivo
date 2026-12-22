import 'package:web/web.dart' as web;

class LocalStore {
  Future<String?> getString(String slot) async =>
      web.window.localStorage.getItem(slot);
  Future<void> setString(String slot, String value) async =>
      web.window.localStorage.setItem(slot, value);
}
