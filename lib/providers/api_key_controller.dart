import 'package:flutter/foundation.dart';

import '../services/token_store.dart';

/// Holds whether the user saved an API key; the key itself stays in the
/// encrypted [TokenStore] and is never kept in this object or on screen.
class ApiKeyController extends ChangeNotifier {
  ApiKeyController(this._store) {
    _load();
  }

  final TokenStore _store;
  bool _hasKey = false;
  bool _disposed = false;

  bool get hasKey => _hasKey;

  /// Keys are letters and digits (with `-` and `_`); anything else would
  /// change the address of the request.
  static final RegExp _allowed = RegExp(r'^[A-Za-z0-9_-]{8,128}$');

  static bool isValid(String key) => _allowed.hasMatch(key);

  Future<void> _load() async {
    final saved = await _store.read();
    _set(saved != null && saved.isNotEmpty);
  }

  /// Saves [key] encrypted; false when it is malformed or could not be saved.
  Future<bool> save(String key) async {
    final trimmed = key.trim();
    if (!isValid(trimmed) || !await _store.write(trimmed)) {
      return false;
    }
    _set(true);
    return true;
  }

  Future<void> clear() async {
    await _store.delete();
    _set(false);
  }

  void _set(bool value) {
    if (_disposed || value == _hasKey) {
      return;
    }
    _hasKey = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
