import 'package:flutter_appauth/flutter_appauth.dart';

import '../../core/config/app_config.dart';
import '../../core/network/session_store.dart';

class AuthConfigurationException implements Exception {
  const AuthConfigurationException();
}

class OidcAuthRepository {
  OidcAuthRepository({
    required this._config,
    SessionStore? sessionStore,
    FlutterAppAuth? appAuth,
  })  : _sessionStore = sessionStore ?? const SessionStore(),
        _appAuth = appAuth ?? const FlutterAppAuth();

  final AppConfig _config;
  final SessionStore _sessionStore;
  final FlutterAppAuth _appAuth;

  Future<void> signIn() async {
    if (!_config.isOidcConfigured) {
      throw const AuthConfigurationException();
    }

    final result = await _appAuth.authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        _config.oidcClientId,
        _config.oidcRedirectUrl,
        issuer: _config.oidcIssuer,
        scopes: const ['openid', 'profile', 'email', 'offline_access'],
      ),
    );
    final accessToken = result.accessToken;
    if (accessToken == null || accessToken.isEmpty) {
      throw const AuthConfigurationException();
    }

    await _sessionStore.saveTokens(
      accessToken: accessToken,
      refreshToken: result.refreshToken,
      idToken: result.idToken,
    );
  }

  Future<void> signOut() => _sessionStore.clear();
}
