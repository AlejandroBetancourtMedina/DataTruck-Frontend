class AppConfig {
  AppConfig._();

  static const String appName = 'Gestión Flota';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  static const String cognitoClientId = '3qnhhc1nk45it76jvu6hrbdkot';

  static const String webCognitoClientId = String.fromEnvironment(
    'COGNITO_WEB_CLIENT_ID',
    defaultValue: cognitoClientId,
  );

  static const String webRedirectUrl = String.fromEnvironment(
    'COGNITO_WEB_REDIRECT_URL',
  );

  static const String cognitoIssuer =
      'https://cognito-idp.us-east-1.amazonaws.com/us-east-1_xuhmXMlvk';

  static const String cognitoDomain =
      'https://us-east-1xuhmxmlvk.auth.us-east-1.amazoncognito.com';

  static const String cognitoLogoutEndpoint = '$cognitoDomain/logout';

  static const String logoutRedirectUrl =
      'cl.gestionflota.mobile://oauthredirect';

  static const String redirectUrl = 'cl.gestionflota.mobile://oauthredirect';

  static const List<String> scopes = ['openid'];
}
