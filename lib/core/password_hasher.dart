import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Нууц үгийг ил хадгалахгүйн тулд hash болгоно (PBKDF2).
class PasswordHasher {
  const PasswordHasher._();

  static const int _iterations = 20000;

  /// Санамсаргүй salt үүсгэнэ. Ижил нууц үг ч өөр hash-тай болно.
  static String newSalt() {
    final random = Random.secure();
    return base64Encode(List.generate(16, (_) => random.nextInt(256)));
  }

  /// Нууц үгийг hash болгоно. Удаан тул тусдаа isolate-д ажиллуулна.
  static Future<String> hash(String password, String salt) =>
      Isolate.run(() => _pbkdf2(password, salt));

  /// Оруулсан нууц үг хадгалсан hash-тай таарч байгаа эсэхийг шалгана.
  static Future<bool> verify(
    String password, {
    required String salt,
    required String expectedHash,
  }) async => await hash(password, salt) == expectedHash;

  /// Hash-ийг 20000 удаа давтаж бодно. Ингэснээр таахад хэцүү болно.
  static String _pbkdf2(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    // Төгсгөлийн 0, 0, 0, 1 бол PBKDF2-ийн блокийн дугаар.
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
