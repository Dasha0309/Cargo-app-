import 'package:cargo_app/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('утас 8 оронтой, 6–9-өөр эхэлнэ', () {
    expect(Validators.phone('99112233'), isNull);
    expect(Validators.phone('60112233'), isNull);
    expect(Validators.phone('59112233'), isNotNull);
    expect(Validators.phone('9911223'), isNotNull);
    expect(Validators.phone('991122334'), isNotNull);
    expect(Validators.phone(null), isNotNull);
  });

  test('нууц үг хамгийн багадаа 6 тэмдэгт', () {
    expect(Validators.password('123456'), isNull);
    expect(Validators.password('12345'), isNotNull);
  });

  test('трак код 8–20 латин үсэг, тоо', () {
    expect(Validators.trackCode('abcd1234'), isNull);
    expect(Validators.trackCode('A' * 20), isNull);
    expect(Validators.trackCode('A' * 7), isNotNull);
    expect(Validators.trackCode('A' * 21), isNotNull);
    expect(Validators.trackCode('ABCD-1234'), isNotNull);
    expect(Validators.trackCode('АБВГ1234'), isNotNull); // кирилл
  });

  test('трак код том үсэг болно', () {
    expect(Validators.normalizeTrackCode(' yt12abcd '), 'YT12ABCD');
  });

  test('жинг кг-аас грамм руу хөрвүүлнэ', () {
    expect(Validators.parseWeightGrams('2.5'), 2500);
    expect(Validators.parseWeightGrams('1,234'), 1234);
    expect(Validators.parseWeightGrams('0.001'), 1);
    expect(Validators.parseWeightGrams('1000'), 1000000);
  });

  test('хязгаараас гадуур, буруу жинг зөвшөөрөхгүй', () {
    for (final value in ['0', '0.000', '-1', '1000.001', '1.2345', 'abc', '']) {
      expect(Validators.parseWeightGrams(value), isNull, reason: value);
    }
  });
}
