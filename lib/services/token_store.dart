import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the user's API token is kept. Unlike [LocalStore] this is encrypted.
abstract interface class TokenStore {
  /// The saved token, or null when there is none or it cannot be read.
  Future<String?> read();

  /// Returns false when the token could not be saved.
  Future<bool> write(String token);

  Future<void> delete();
}

/// Keeps the token in the iOS Keychain or the Android Keystore through
/// `flutter_secure_storage`, never in plain preferences.
///
/// The Keystore, the Keychain or a browser without a secure context can fail
/// at any time, so every call catches its errors: a broken secure storage must
/// not stop the app from starting.
class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _key = 'api_token';

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on Object catch (error) {
      debugPrint('Secure storage read failed: $error');
      return null;
    }
  }

  @override
  Future<bool> write(String token) async {
    try {
      await _storage.write(key: _key, value: token);
      return true;
    } on Object catch (error) {
      debugPrint('Secure storage write failed: $error');
      return false;
    }
  }

  @override
  Future<void> delete() async {
    try {
      await _storage.delete(key: _key);
    } on Object catch (error) {
      debugPrint('Secure storage delete failed: $error');
    }
  }
}

/// A token store that forgets everything on exit; used by tests.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._token]);

  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<bool> write(String token) async {
    _token = token;
    return true;
  }

  @override
  Future<void> delete() async => _token = null;
}
