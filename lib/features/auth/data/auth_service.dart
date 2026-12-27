import 'package:flutter/foundation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/auth_session.dart';

abstract class AuthGateway {
  Future<AuthSession> login(String identifier, String password);
  Future<AuthSession?> restoreSession();
  Future<AuthSession> refreshSession();
  Future<void> logout();
  Future<String> requestPasswordReset(String email);
  Future<AuthSession> changePassword({
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  });
}

class AuthService implements AuthGateway {
  AuthService({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _apiClient = apiClient,
       _tokenStorage = tokenStorage;

  factory AuthService.create() {
    return AuthService(
      apiClient: ApiClient(baseUrl: AppConfig.apiBaseUrl),
      tokenStorage: SecureTokenStorage(),
    );
  }

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  @override
  Future<AuthSession> login(String identifier, String password) async {
    final installationId = await _tokenStorage.installationId();
    final payload = await _apiClient.postJson(
      '/auth/token',
      body: {
        'identifier': identifier.trim(),
        'password': password,
        'device': {
          'installation_id': installationId,
          'platform': _platformName,
          'app_version': '1.0.0',
          'device_name': '',
        },
      },
    );
    final session = AuthSession.fromTokenResponse(payload);
    await _save(session);
    return session;
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final stored = await _tokenStorage.readTokens();
    if (stored == null) return null;
    try {
      final profile = await _apiClient.getJson(
        '/me',
        accessToken: stored.accessToken,
      );
      return AuthSession(
        accessToken: stored.accessToken,
        refreshToken: stored.refreshToken,
        member: AuthMember.fromJson(profile),
      );
    } on ApiException catch (error) {
      if (error.isUnauthorized) return refreshSession();
      await _forgetEndedSession(error);
      rethrow;
    }
  }

  @override
  Future<AuthSession> refreshSession() async {
    final stored = await _tokenStorage.readTokens();
    if (stored == null) {
      throw const ApiException(
        code: 'TOKEN_INVALID',
        message: 'Your session has ended. Please sign in again.',
        statusCode: 401,
      );
    }
    try {
      final payload = await _apiClient.postJson(
        '/auth/token/refresh',
        body: {'refresh_token': stored.refreshToken},
      );
      final session = AuthSession.fromTokenResponse(payload);
      await _save(session);
      return session;
    } on ApiException catch (error) {
      await _forgetEndedSession(error);
      rethrow;
    }
  }

  /// Keeps the saved sign-in unless the server itself refused it.
  Future<void> _forgetEndedSession(ApiException error) async {
    if (error.endsSession) await _tokenStorage.clearTokens();
  }

  @override
  Future<void> logout() async {
    final stored = await _tokenStorage.readTokens();
    try {
      if (stored != null) {
        await _apiClient.postJson(
          '/auth/logout',
          accessToken: stored.accessToken,
        );
      }
    } finally {
      await _tokenStorage.clearTokens();
    }
  }

  @override
  Future<String> requestPasswordReset(String email) async {
    final payload = await _apiClient.postJson(
      '/auth/password/forgot',
      body: {'email': email.trim()},
    );
    return payload['message']?.toString() ??
        'If the account exists, password reset instructions have been sent.';
  }

  /// The server ends every mobile session and returns new tokens for this one.
  @override
  Future<AuthSession> changePassword({
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  }) async {
    final payload = await _apiClient.postJson(
      '/auth/password/change',
      accessToken: accessToken,
      body: {'current_password': currentPassword, 'new_password': newPassword},
    );
    final session = AuthSession.fromTokenResponse(payload);
    await _save(session);
    return session;
  }

  Future<void> _save(AuthSession session) {
    return _tokenStorage.saveTokens(
      StoredTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      ),
    );
  }

  String get _platformName {
    if (defaultTargetPlatform == TargetPlatform.iOS) return 'ios';
    return 'android';
  }
}
