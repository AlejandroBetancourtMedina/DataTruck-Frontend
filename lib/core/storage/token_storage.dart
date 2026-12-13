import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    String? idToken,
  }) async {
    await _storage.write(key: 'access_token', value: accessToken);

    if (refreshToken != null) {
      await _storage.write(key: 'refresh_token', value: refreshToken);
    }

    if (idToken != null) {
      await _storage.write(key: 'id_token', value: idToken);
    }
  }

  Future<String?> getAccessToken() {
    return _storage.read(key: 'access_token');
  }

  Future<String?> getRefreshToken() {
    return _storage.read(key: 'refresh_token');
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    await _storage.delete(key: 'id_token');
  }
}
