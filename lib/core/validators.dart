import 'app_config.dart';

/// Формын шалгалтууд. Зөв бол null, буруу бол алдааны текст буцаана.
class Validators {
  const Validators._();

  static final _phone = RegExp(r'^[6-9][0-9]{7}$');
  static final _trackCode = RegExp(r'^[A-Z0-9]{8,20}$');
  static final _weight = RegExp(r'^([0-9]{1,4})(?:[.,]([0-9]{1,3}))?$');

  /// Нэр хоосон эсэхийг шалгана.
  static String? name(String? value) =>
      (value ?? '').trim().isEmpty ? 'Нэрээ оруулна уу' : null;

  /// Утас 8 оронтой, 6–9-өөр эхэлсэн эсэхийг шалгана.
  static String? phone(String? value) => _phone.hasMatch((value ?? '').trim())
      ? null
      : 'Утас 8 оронтой, 6–9-өөр эхэлнэ';

  /// Нууц үг 6-аас доошгүй тэмдэгттэй эсэхийг шалгана.
  static String? password(String? value) =>
      (value ?? '').length >= 6 ? null : 'Нууц үг хамгийн багадаа 6 тэмдэгт';

  /// Трак код 8–20 латин үсэг, тоо мөн эсэхийг шалгана.
  static String? trackCode(String? value) =>
      _trackCode.hasMatch(normalizeTrackCode(value ?? ''))
      ? null
      : 'Трак код 8–20 тэмдэгт, зөвхөн латин үсэг, тоо';

  /// Тайлбар хоосон эсэхийг шалгана.
  static String? description(String? value) =>
      (value ?? '').trim().isEmpty ? 'Барааны тайлбар оруулна уу' : null;

  /// Оруулсан жин зөв эсэхийг шалгана.
  static String? weight(String? value) => parseWeightGrams(value ?? '') == null
      ? 'Жин 0-ээс их, 1000 кг хүртэл (таслалаас хойш 3 орон)'
      : null;

  /// Трак кодын зайг авч, том үсэг болгоно.
  static String normalizeTrackCode(String value) => value.trim().toUpperCase();

  /// Кг-ийг грамм болгоно: 2.5 → 2500. Буруу бол null.
  static int? parseWeightGrams(String value) {
    final match = _weight.firstMatch(value.trim());
    if (match == null) return null;
    final kilograms = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(3, '0');
    final grams = kilograms * 1000 + int.parse(fraction);
    return grams > 0 && grams <= AppConfig.maxWeightGrams ? grams : null;
  }
}
