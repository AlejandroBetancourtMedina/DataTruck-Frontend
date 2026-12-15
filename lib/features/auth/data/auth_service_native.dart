import 'package:flutter_appauth/flutter_appauth.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/models/user.dart';

void captureWebAuthCallback() {}

class AuthService {
  final FlutterAppAuth _appAuth = const FlutterAppAuth();

  final TokenStorage tokenStorage;
  final ApiClient apiClient;

  AuthService({required this.tokenStorage, required this.apiClient});

  Future<User?> restoreSession() async => null;

  Future<void> logout() async {
    try {
      await _appAuth.endSession(
        EndSessionRequest(
          postLogoutRedirectUrl: AppConfig.logoutRedirectUrl,
          serviceConfiguration: AuthorizationServiceConfiguration(
            authorizationEndpoint:
                '${AppConfig.cognitoDomain}/oauth2/authorize',
            tokenEndpoint: '${AppConfig.cognitoDomain}/oauth2/token',
            endSessionEndpoint: AppConfig.cognitoLogoutEndpoint,
          ),
          additionalParameters: {
            'client_id': AppConfig.cognitoClientId,
            'logout_uri': AppConfig.logoutRedirectUrl,
          },
        ),
      );
    } finally {
      await tokenStorage.clearTokens();
    }
  }

  Future<User> login() async {
    final result = await _appAuth.authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        AppConfig.cognitoClientId,
        AppConfig.redirectUrl,
        promptValues: ['login'],
        serviceConfiguration: AuthorizationServiceConfiguration(
          authorizationEndpoint: '${AppConfig.cognitoDomain}/oauth2/authorize',
          tokenEndpoint: '${AppConfig.cognitoDomain}/oauth2/token',
        ),
        scopes: AppConfig.scopes,
      ),
    );

    final accessToken = result.accessToken;

    if (accessToken == null || accessToken.isEmpty) {
      throw StateError('No se recibió el Access Token');
    }

    await tokenStorage.clearTokens();

    await tokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: result.refreshToken,
      idToken: result.idToken,
    );

    try {
      return await getCurrentUser();
    } catch (_) {
      await tokenStorage.clearTokens();
      rethrow;
    }
  }

  Future<User> getCurrentUser() async {
    final response = await apiClient.dio.get('/auth/me');

    return User.fromJson(
      Map<String, dynamic>.from(response.data['user'] as Map),
    );
  }
}
