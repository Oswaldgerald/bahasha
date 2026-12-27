import 'dart:developer';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class StoredTokens {
  const StoredTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}

abstract class TokenStorage {
  Future<StoredTokens?> readTokens();
  Future<void> saveTokens(StoredTokens tokens);
  Future<void> clearTokens();
  Future<String> installationId();
}

/// Keeps the sign-in in the phone's secure storage.
///
/// When that storage cannot be written, the sign-in lasts until the app closes.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'bahasha_access_token';
  static const _refreshTokenKey = 'bahasha_refresh_token';
  static const _installationIdKey = 'bahasha_installation_id';

  final FlutterSecureStorage _storage;
  StoredTokens? _tokens;
  String? _installationId;

  @override
  Future<StoredTokens?> readTokens() async => _tokens ??= await _readTokens();

  Future<StoredTokens?> _readTokens() async {
    final [accessToken, refreshToken] = await Future.wait([
      _storage.read(key: _accessTokenKey),
      _storage.read(key: _refreshTokenKey),
    ]);
    if (accessToken == null || refreshToken == null) return null;
    return StoredTokens(accessToken: accessToken, refreshToken: refreshToken);
  }

  @override
  Future<void> saveTokens(StoredTokens tokens) async {
    _tokens = tokens;
    await _tryStorage(
      () => Future.wait([
        _storage.write(key: _accessTokenKey, value: tokens.accessToken),
        _storage.write(key: _refreshTokenKey, value: tokens.refreshToken),
      ]),
    );
  }

  @override
  Future<void> clearTokens() async {
    _tokens = null;
    await _tryStorage(
      () => Future.wait([
        _storage.delete(key: _accessTokenKey),
        _storage.delete(key: _refreshTokenKey),
      ]),
    );
  }

  @override
  Future<String> installationId() async {
    return _installationId ??=
        await _tryStorage(_savedInstallationId) ?? const Uuid().v4();
  }

  Future<String> _savedInstallationId() async {
    final existing = await _storage.read(key: _installationIdKey);
    if (existing != null) return existing;
    final generated = const Uuid().v4();
    await _storage.write(key: _installationIdKey, value: generated);
    return generated;
  }

  /// Returns null when the phone's secure storage fails.
  Future<T?> _tryStorage<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Exception catch (error) {
      log('Secure storage failed.', name: 'bahasha.storage', error: error);
      return null;
    }
  }
}
