/// Хэрэглэгчид харуулах алдаа.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  /// Алдааг хэвлэхэд зөвхөн мессеж нь гарна.
  @override
  String toString() => message;
}

/// Алдааг дэлгэцэд харуулах текст болгоно.
String errorText(Object error) =>
    error is AppException ? error.message : 'Алдаа гарлаа. Дахин оролдоно уу';
