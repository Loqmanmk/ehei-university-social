# Frontend — couche réseau

Le frontend utilise `ApiClient` comme point d'entrée unique pour l'API.

L'URL peut être modifiée sans changer le code :

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

- émulateur Android : `http://10.0.2.2:3000`
- téléphone réel : `http://ADRESSE_IP_DU_PC:3000`
- staging : URL HTTPS de l'API staging

Les tokens d'accès ne doivent pas être stockés dans `SharedPreferences` ni dans
les widgets. `SessionStore` utilise le stockage sécurisé de la plateforme.

## OIDC mobile

La connexion utilise AppAuth avec Authorization Code + PKCE. Les paramètres
sont injectés sans être commités :

```powershell
flutter run `
  --dart-define=OIDC_ISSUER_URL=https://identity.example.com/realms/ehei `
  --dart-define=OIDC_CLIENT_ID=university-mobile `
  --dart-define=OIDC_REDIRECT_URL=com.ehei.universitysocial:/oauthredirect
```

Le client OIDC doit être public/mobile, utiliser PKCE et ne jamais contenir de
client secret dans l'application.
