import 'app_config.dart';

/// Жинг тарифаар үржүүлж үнэ бодно. 3000₮-өөс бага бол 3000₮ болгоно.
int calculatePrice(int weightGrams, {int tariffPerKg = AppConfig.tariffPerKg}) {
  // 500 нэмж байгаа нь ойрын төгрөг рүү дугуйлах гэсэн юм.
  final price = (weightGrams * tariffPerKg + 500) ~/ 1000;
  return price < AppConfig.minPrice ? AppConfig.minPrice : price;
}
