import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';

enum LoadState { loading, error, ready }

/// Өгөгдөл уншдаг provider-уудын нийтлэг хэсэг: уншиж байна, алдаа, бэлэн.
abstract class LoadProvider extends ChangeNotifier {
  LoadState _state = LoadState.loading;
  String _error = '';
  bool _disposed = false;

  /// Одоогийн төлөв.
  LoadState get state => _state;

  /// Алдааны текст.
  String get error => _error;

  /// Өгөгдлөө сангаас уншина. Удамшсан анги бүр өөрөө бичнэ.
  @protected
  Future<void> fetch();

  /// Өгөгдлийг уншаад дэлгэцэд мэдэгдэнэ.
  Future<void> load() async {
    if (_state == LoadState.error) {
      _state = LoadState.loading;
      notifyListeners();
    }
    try {
      await fetch();
      _state = LoadState.ready;
    } catch (e) {
      debugPrint('Өгөгдөл уншихад алдаа: $e');
      _error = errorText(e);
      _state = LoadState.error;
    }
    // Уншиж байх хооронд дэлгэц хаагдсан байж болно.
    if (!_disposed) notifyListeners();
  }

  /// Дэлгэц хаагдсаныг тэмдэглэнэ.
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
