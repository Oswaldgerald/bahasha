import 'api_client.dart';
import 'api_exception.dart';

class AuthenticatedApiClient {
  AuthenticatedApiClient({
    required ApiClient apiClient,
    required String? Function() accessToken,
    required Future<String?> Function() refreshAccessToken,
  }) : _apiClient = apiClient,
       _accessToken = accessToken,
       _refreshAccessToken = refreshAccessToken;

  final ApiClient _apiClient;
  final String? Function() _accessToken;
  final Future<String?> Function() _refreshAccessToken;

  Future<Map<String, dynamic>> getJson(String path) {
    return _withRefresh(
      (token) => _apiClient.getJson(path, accessToken: token),
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String> headers = const {},
  }) {
    return _withRefresh(
      (token) => _apiClient.postJson(
        path,
        accessToken: token,
        body: body,
        headers: headers,
      ),
    );
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    required Map<String, dynamic> body,
  }) {
    return _withRefresh(
      (token) => _apiClient.patchJson(path, accessToken: token, body: body),
    );
  }

  Future<Map<String, dynamic>> _withRefresh(
    Future<Map<String, dynamic>> Function(String token) request,
  ) async {
    final token = _accessToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        code: 'TOKEN_INVALID',
        message: 'Your session has ended. Please sign in again.',
        statusCode: 401,
      );
    }
    try {
      return await request(token);
    } on ApiException catch (error) {
      if (!error.isUnauthorized) rethrow;
      final newToken = await _tokenAfter(token);
      if (newToken == null || newToken.isEmpty) rethrow;
      return request(newToken);
    }
  }

  /// Reuses a renewal that finished while the rejected request was running.
  Future<String?> _tokenAfter(String rejectedToken) async {
    final current = _accessToken();
    return current == rejectedToken ? _refreshAccessToken() : current;
  }
}
