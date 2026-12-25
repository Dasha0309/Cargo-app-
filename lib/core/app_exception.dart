/// Хэрэглэгчид шууд харуулж болох монгол мессежтэй алдаа.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
