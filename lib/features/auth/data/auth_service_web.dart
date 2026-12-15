import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:web/web.dart' as web;

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/models/user.dart';

const _pendingKey = 'datatruck.cognito.pending';
const _maxCallbackAge = Duration(minutes: 10);
Uri? _callback;

// Preserve the callback in memory only. Remove the authorization code from
// the address bar before the router initializes.
void captureWebAuthCallback() {
  final url = Uri.base;
  if (!url.queryParameters.containsKey('code') &&
      !url.queryParameters.containsKey('error')) {
    return;
  }
  _callback = url;
  web.window.history.replaceState(null, '', url.path);
}

String _randomValue() {
  final random = Random.secure();
  final bytes = List<int>.generate(32, (_) => random.nextInt(256));
  return base64UrlEncode(bytes).replaceAll('=', '');
}

class AuthService {
  final TokenStorage tokenStorage;
  final ApiClient apiClient;

  AuthService({required this.tokenStorage, required this.apiClient});

  String get _returnUrl {
    final configured = AppConfig.webRedirectUrl;
    final url = configured.isEmpty
        ? Uri.parse(web.document.baseURI)
        : Uri.parse(configured);
    final loopback = url.host == 'localhost' || url.host == '127.0.0.1';
    if ((url.scheme != 'https' && !(loopback && url.scheme == 'http')) ||
        url.origin != Uri.base.origin ||
        url.hasQuery ||
        url.hasFragment) {
      throw StateError('La URL de retorno web no es válida.');
    }
    return url.toString();
  }

  Future<User?> login() async {
    final verifier = _randomValue();
    final state = _randomValue();
    final returnUrl = _returnUrl;
    final challenge = base64UrlEncode(
      sha256.convert(ascii.encode(verifier)).bytes,
    ).replaceAll('=', '');

    await tokenStorage.clearTokens();
    web.window.sessionStorage.setItem(
      _pendingKey,
      jsonEncode({
        'state': state,
        'verifier': verifier,
        'returnUrl': returnUrl,
        'startedAt': DateTime.now().millisecondsSinceEpoch,
      }),
    );
    final authorize = Uri.parse(
      '${AppConfig.cognitoDomain}/oauth2/authorize',
    ).replace(queryParameters: {
      'response_type': 'code',
      'client_id': AppConfig.webCognitoClientId,
      'redirect_uri': returnUrl,
      'scope': AppConfig.scopes.join(' '),
      'state': state,
      'code_challenge_method': 'S256',
      'code_challenge': challenge,
      'prompt': 'login',
    });
    web.window.location.assign(authorize.toString());
    return null;
  }

  Future<User?> restoreSession() async {
    final callback = _callback;
    _callback = null;
    if (callback != null) {
      final storage = web.window.sessionStorage;
      final raw = storage.getItem(_pendingKey);
      storage.removeItem(_pendingKey);
      await tokenStorage.clearTokens();

      final pending = raw == null ? null : jsonDecode(raw);
      final code = callback.queryParameters['code'];
      final state = callback.queryParameters['state'];
      final startedAt = pending is Map ? pending['startedAt'] : null;
      final age = startedAt is int
          ? DateTime.now().millisecondsSinceEpoch - startedAt
          : -1;
      if (pending is! Map ||
          pending['returnUrl'] != _returnUrl ||
          callback.origin + callback.path != _returnUrl ||
          age < 0 ||
          age > _maxCallbackAge.inMilliseconds ||
          state == null ||
          state != pending['state'] ||
          pending['verifier'] is! String ||
          callback.queryParameters.containsKey('error') ||
          code == null ||
          code.isEmpty) {
        throw StateError('El inicio de sesión expiró o fue cancelado.');
      }

      final tokenClient = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );
      try {
        final response = await tokenClient.post<Map<String, dynamic>>(
          '${AppConfig.cognitoDomain}/oauth2/token',
          data: Uri(queryParameters: {
            'grant_type': 'authorization_code',
            'client_id': AppConfig.webCognitoClientId,
            'redirect_uri': _returnUrl,
            'code': code,
            'code_verifier': pending['verifier'] as String,
          }).query,
          options: Options(
            contentType: Headers.formUrlEncodedContentType,
          ),
        );
        final accessToken = response.data?['access_token'];
        if (accessToken is! String || accessToken.isEmpty) {
          throw StateError('No se recibió el token de acceso.');
        }
        await tokenStorage.saveTokens(accessToken: accessToken);
      } catch (_) {
        // Dio exceptions can include the OAuth request body.
        throw StateError('No fue posible completar el inicio de sesión.');
      } finally {
        tokenClient.close();
      }
    }

    if (await tokenStorage.getAccessToken() == null) return null;
    try {
      return await getCurrentUser();
    } catch (_) {
      await tokenStorage.clearTokens();
      if (callback != null) {
        throw StateError('No fue posible verificar la sesión con la API.');
      }
      return null;
    }
  }

  Future<void> logout() async {
    await tokenStorage.clearTokens();
    web.window.sessionStorage.removeItem(_pendingKey);
    final logout = Uri.parse(AppConfig.cognitoLogoutEndpoint).replace(
      queryParameters: {
        'client_id': AppConfig.webCognitoClientId,
        'logout_uri': _returnUrl,
      },
    );
    web.window.location.replace(logout.toString());
  }

  Future<User> getCurrentUser() async {
    final response = await apiClient.dio.get('/auth/me');
    return User.fromJson(
      Map<String, dynamic>.from(response.data['user'] as Map),
    );
  }
}
