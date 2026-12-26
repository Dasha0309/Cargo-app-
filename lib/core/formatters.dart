import 'package:flutter/services.dart';

/// Үнийг мянгатаар нь зайлж бичнэ: 12500 → 12 500₮.
String formatPrice(int price) {
  final digits = price.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '$buffer₮';
}

/// Граммыг кг болгож бичнэ: 2500 → 2.5 кг.
String formatWeight(int grams) {
  final kilograms = (grams / 1000).toStringAsFixed(3);
  // Сүүлийн илүү тэг, цэгийг авна: 2.500 → 2.5, 3.000 → 3.
  return '${kilograms.replaceFirst(RegExp(r'\.?0+$'), '')} кг';
}

/// Огноог 2026.12.26 09:05 хэлбэрээр бичнэ.
String formatDate(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.year}.${two(date.month)}.${two(date.day)} '
      '${two(date.hour)}:${two(date.minute)}';
}

/// Бичиж байх үед үсгийг том болгоно.
class UpperCaseFormatter extends TextInputFormatter {
  const UpperCaseFormatter();

  /// Шинэ текстийг том үсгээр солино.
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
