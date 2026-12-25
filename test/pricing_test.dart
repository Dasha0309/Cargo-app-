import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/core/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('2.5 кг → 6250₮', () {
    expect(calculatePrice(2500, tariffPerKg: 2500), 6250);
  });

  test('1.234 кг → 3085₮', () {
    expect(calculatePrice(1234, tariffPerKg: 2500), 3085);
  });

  test('0.5 кг → доод үнэ 3000₮', () {
    expect(calculatePrice(500, tariffPerKg: 2500), 3000);
  });

  test('бүхэл төгрөгт ойрын тоо руу дугуйлна', () {
    expect(calculatePrice(1201, tariffPerKg: 2600), 3123); // 3122.6
    expect(calculatePrice(1204, tariffPerKg: 2600), 3130); // 3130.4
  });

  test('тариф оюутны кодын сүүлийн цифрээс бодогдоно', () {
    expect(AppConfig.studentCodeLastDigit, inInclusiveRange(0, 9));
    expect(AppConfig.tariffPerKg, 2500 + 100 * AppConfig.studentCodeLastDigit);
  });
}
