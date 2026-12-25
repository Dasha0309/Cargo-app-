import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Нууц үгийг PBKDF2-HMAC-SHA256 аргаар hash хийнэ.
///
/// Хэрэглэгч бүр өөр salt-тай тул ижил нууц үг ч өөр hash-тай болно.
class PasswordHasher {
  const PasswordHasher._();

  static const int _iterations = 20000;

  static String newSalt() {
    final random = Random.secure();
    return base64Encode(List.generate(16, (_) => random.nextInt(256)));
  }

  /// Тооцоолол удаан тул UI гацахгүйн тулд тусдаа isolate-д ажиллана.
  static Future<String> hash(String password, String salt) =>
      Isolate.run(() => _pbkdf2(password, salt));

  static Future<bool> verify(
    String password, {
    required String salt,
    required String expectedHash,
  }) async => await hash(password, salt) == expectedHash;

  static String _pbkdf2(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    // Гаралт нэг SHA-256 блок (32 байт) тул блокийн дугаар үргэлж 1.
    var block = hmac.convert([...base64Decode(salt), 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(block);
    for (var i = 1; i < _iterations; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return base64Encode(result);
  }
}
