import 'package:flutter/foundation.dart';

/// Dasar semua ViewModel: isLoading, error, dan load().
abstract class LoadableViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _disposed = false;
  String? _error;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  Future<void> load();

  @protected
  Future<void> runLoad(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      _hasLoaded = true;
    } catch (e) {
      _error = 'Gagal memuat data. ($e)';
    }
    _isLoading = false;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
