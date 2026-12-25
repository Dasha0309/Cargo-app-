/// Аппын тогтмол утгууд.
class AppConfig {
  const AppConfig._();

  // TODO(оюутан): өөрийн оюутны кодын сүүлийн цифрийг энд бичнэ.
  static const int studentCodeLastDigit = 0;

  /// 1 кг-ийн тариф, төгрөгөөр.
  static const int tariffPerKg = 2500 + 100 * studentCodeLastDigit;

  /// Нэг ачааны хамгийн бага үнэ, төгрөгөөр.
  static const int minPrice = 3000;

  /// Нэг ачааны хамгийн их жин: 1000 кг, граммаар.
  static const int maxWeightGrams = 1000 * 1000;

  // Туршилтын админ. Өгөгдлийн сан анх үүсэхэд нэмэгдэнэ.
  static const String adminName = 'Админ';
  static const String adminPhone = '99000000';
  static const String adminPassword = 'admin123';
}
