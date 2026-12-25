import 'package:flutter/foundation.dart';

enum StartupState { loading, ready, error }

/// Апп нээгдэхэд өгөгдлийн санг бэлдэх явцыг хадгална.
class StartupProvider extends ChangeNotifier {
  StartupProvider(this._initialize);

  final Future<void> Function() _initialize;

  StartupState _state = StartupState.loading;
  StartupState get state => _state;

  Future<void> start() async {
    _state = StartupState.loading;
    notifyListeners();
    try {
      await _initialize();
      _state = StartupState.ready;
    } catch (e) {
      debugPrint('Өгөгдлийн сан нээхэд алдаа: $e');
      _state = StartupState.error;
    }
    notifyListeners();
  }
}
