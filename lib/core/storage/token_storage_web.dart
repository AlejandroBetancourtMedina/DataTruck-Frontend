import 'package:web/web.dart' as web;

class TokenStorage {
  static const _accessKey = 'datatruck.access_token';

  // Only the bearer token is needed by the existing API. Keep it tab-scoped.
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    String? idToken,
  }) async {
    web.window.sessionStorage.setItem(_accessKey, accessToken);
  }

  Future<String?> getAccessToken() async =>
      web.window.sessionStorage.getItem(_accessKey);

  Future<String?> getRefreshToken() async => null;

  Future<void> clearTokens() async {
    web.window.sessionStorage.removeItem(_accessKey);
  }
}
