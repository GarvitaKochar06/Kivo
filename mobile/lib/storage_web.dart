import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

class LocalStore {
  Future<String?> getString(String slot) async =>
      web.window.localStorage.getItem(slot);

  Future<void> replace(String slot, String? before, String? next) async {
    final result = await web.window.navigator.locks
        .request(
          slot,
          ((JSAny? lock) {
            final db = web.window.localStorage;
            if (db.getItem(slot) != before) return false.toJS;
            if (next == null) {
              db.removeItem(slot);
            } else {
              db.setItem(slot, next);
            }
            return true.toJS;
          }).toJS,
        )
        .toDart;
    if (!(result as JSBoolean).toDart) throw StateError('Journal changed');
  }

  Future<void> exportFile(String sealedData, String name) async {
    final blob = web.Blob(
      [sealedData.toJS].toJS,
      web.BlobPropertyBag(type: 'application/octet-stream'),
    );
    final url = web.URL.createObjectURL(blob);
    final a = web.HTMLAnchorElement()
      ..href = url
      ..download = name;
    a.click();
    Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  }

  Future<String?> pickFile({bool csv = false}) async {
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = csv ? '.csv,text/csv' : '.kivo';
    final done = Completer<String?>();
    input.addEventListener(
      'cancel',
      ((web.Event e) {
        if (!done.isCompleted) done.complete(null);
      }).toJS,
    );
    input.addEventListener(
      'change',
      ((web.Event e) {
        final file = input.files?.item(0);
        if (file == null) {
          done.complete(null);
          return;
        }
        if (file.size > 5242880) {
          done.completeError(const FormatException());
          return;
        }
        done.complete(file.text().toDart.then((v) => v.toDart));
      }).toJS,
    );
    input.click();
    return done.future;
  }
}
