import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the JWT access + refresh tokens in encrypted storage
/// (Android Keystore / iOS Keychain), so the user stays logged in
/// after the app is closed.
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  // Kept in memory too, so every request doesn't have to decrypt them again.
  String? _access;
  String? _refresh;
  bool _loaded = false;

  final _cleared = StreamController<void>.broadcast();

  /// Fires whenever the tokens are deleted (logout, or the session expired),
  /// so the app can switch to the logged-out state wherever it is.
  Stream<void> get cleared => _cleared.stream;

  Future<String?> readAccess() async {
    await _load();
    return _access;
  }

  Future<String?> readRefresh() async {
    await _load();
    return _refresh;
  }

  /// True when a refresh token is saved, i.e. the user logged in before.
  Future<bool> hasSession() async => await readRefresh() != null;

  Future<void> save({required String access, required String refresh}) async {
    _access = access;
    _refresh = refresh;
    _loaded = true;
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  Future<void> clear() async {
    _access = null;
    _refresh = null;
    _loaded = true;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    _cleared.add(null);
  }

  void dispose() => _cleared.close();

  Future<void> _load() async {
    if (_loaded) return;
    try {
      _access = await _storage.read(key: _accessKey);
      _refresh = await _storage.read(key: _refreshKey);
    } on PlatformException {
      // Unreadable storage (e.g. restored from a backup onto a new phone):
      // start logged out instead of crashing.
      await _storage.deleteAll();
    }
    _loaded = true;
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  final storage = TokenStorage();
  ref.onDispose(storage.dispose);
  return storage;
});
