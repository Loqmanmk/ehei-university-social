class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.oidcIssuer = '',
    this.oidcClientId = '',
    this.oidcRedirectUrl = 'com.ehei.universitysocial:/oauthredirect',
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:3000',
      ),
      oidcIssuer: String.fromEnvironment('OIDC_ISSUER_URL'),
      oidcClientId: String.fromEnvironment('OIDC_CLIENT_ID'),
      oidcRedirectUrl: String.fromEnvironment(
        'OIDC_REDIRECT_URL',
        defaultValue: 'com.ehei.universitysocial:/oauthredirect',
      ),
    );
  }

  final String apiBaseUrl;
  final String oidcIssuer;
  final String oidcClientId;
  final String oidcRedirectUrl;

  bool get isOidcConfigured => oidcIssuer.isNotEmpty && oidcClientId.isNotEmpty;
}
