// Where the API token of the signed-in person is kept between launches.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class TokenStore {
  /// The stored token, or null.
  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();
}

/// [TokenStore] in the secure storage of the platform (Keystore, Keychain).
/// The token is also kept in memory, since it is read before every request.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  ]) : _storage = storage;

  static const _key = 'api_token';

  final FlutterSecureStorage _storage;
  bool _loaded = false;
  String? _token;

  @override
  Future<String?> read() async {
    if (!_loaded) {
      _token = await _storage.read(key: _key);
      _loaded = true;
    }
    return _token;
  }

  @override
  Future<void> write(String token) async {
    await _storage.write(key: _key, value: token);
    _token = token;
    _loaded = true;
  }

  @override
  Future<void> clear() async {
    _token = null;
    _loaded = true;
    await _storage.delete(key: _key);
  }
}

/// [TokenStore] in memory only.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._token]);

  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}
