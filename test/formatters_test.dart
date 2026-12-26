import 'package:cargo_app/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('үнийг мянгатаар зайлна', () {
    expect(formatPrice(0), '0₮');
    expect(formatPrice(3000), '3 000₮');
    expect(formatPrice(1234567), '1 234 567₮');
  });

  test('жингийн илүү тэгийг хасна', () {
    expect(formatWeight(2500), '2.5 кг');
    expect(formatWeight(1234), '1.234 кг');
    expect(formatWeight(10000), '10 кг');
    expect(formatWeight(1000000), '1000 кг');
  });

  test('огноог бүтэн бичнэ', () {
    expect(formatDate(DateTime(2026, 1, 5, 9, 7)), '2026.01.05 09:07');
  });
}
