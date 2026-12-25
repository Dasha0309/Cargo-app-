import 'app_config.dart';

/// Жин × тариф, бүхэл төгрөгт дугуйлна. [AppConfig.minPrice]-аас багагүй.
///
/// Жин граммаар бүхэл тоо тул бутархайн нарийвчлалын алдаа гарахгүй:
/// 1234 г × 2500₮ / 1000 = 3085₮.
int calculatePrice(int weightGrams, {int tariffPerKg = AppConfig.tariffPerKg}) {
  // 500 нэмснээр бүхэл тоон хуваалт ойрын бүхэл рүү дугуйлна.
  final price = (weightGrams * tariffPerKg + 500) ~/ 1000;
  return price < AppConfig.minPrice ? AppConfig.minPrice : price;
}
