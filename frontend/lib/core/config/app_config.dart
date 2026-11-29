class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.oidcIssuer = '',
    this.oidcClientId = '',
    this.oidcRedirectUrl = 'com.ehei.universitysocial:/oauthredirect',
    this.defaultClassGroupId = '',
    this.defaultConversationId = '',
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
      defaultClassGroupId: String.fromEnvironment('DEFAULT_CLASS_GROUP_ID'),
      defaultConversationId: String.fromEnvironment('DEFAULT_CONVERSATION_ID'),
    );
  }

  final String apiBaseUrl;
  final String oidcIssuer;
  final String oidcClientId;
  final String oidcRedirectUrl;
  final String defaultClassGroupId;
  final String defaultConversationId;

  bool get isOidcConfigured => oidcIssuer.isNotEmpty && oidcClientId.isNotEmpty;
}
