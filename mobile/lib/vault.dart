import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import 'book.dart';

class Vault {
  final SecretKey key;
  final List<int> salt;
  final cipher = AesGcm.with256bits();
  Vault._(this.key, this.salt);
  static Future<Vault> derive(String password, String? data) async {
    final salt = data == null
        ? await SecretKeyData.random(length: 16).extractBytes()
        : base64Decode(jsonDecode(data)['salt']);
    final kdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 600000,
      bits: 256,
    );
    final key = await kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return Vault._(key, salt);
  }

  Future<String> seal(Book book) async {
    final box = await cipher.encrypt(
      utf8.encode(jsonEncode(book)),
      secretKey: key,
    );
    return jsonEncode({
      'version': 1,
      'salt': base64Encode(salt),
      'data': base64Encode(box.concatenation()),
    });
  }

  Future<Book> open(String data) async {
    final map = jsonDecode(data);
    if (map['version'] != 1) throw const FormatException();
    final box = SecretBox.fromConcatenation(
      base64Decode(map['data']),
      nonceLength: cipher.nonceLength,
      macLength: cipher.macAlgorithm.macLength,
    );
    return Book.read(
      jsonDecode(utf8.decode(await cipher.decrypt(box, secretKey: key))),
    );
  }
}
