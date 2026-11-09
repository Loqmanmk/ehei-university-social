# Étape 6 — Authentification et autorisation

## Décision

Les permissions sont contrôlées côté serveur avec les rôles suivants :

- `STUDENT`
- `PROFESSOR`
- `UNIVERSITY_ADMIN`

Le décorateur `@Roles(...)` décrit les rôles autorisés sur une route et
`RolesGuard` refuse les requêtes non authentifiées ou insuffisamment autorisées.

## Règles de sécurité

- l'application mobile ne décide jamais seule des permissions
- une absence d'utilisateur authentifié produit `401 Unauthorized`
- un rôle insuffisant produit `403 Forbidden`
- les permissions sont évaluées à chaque requête sensible
- les invitations administratives seront accessibles uniquement à
  `UNIVERSITY_ADMIN`
- l'administration d'une classe sera contrôlée avec le rôle professeur et
  l'identifiant exact de la classe

## Limite actuelle

Le guard est prêt, mais le mécanisme de connexion et de validation des tokens
n'est pas encore branché sur un fournisseur réel. La vérification OIDC/JWT est
maintenant préparée avec validation de la signature via JWKS, de l'issuer, de
l'audience et des claims d'identité.

Le rôle n'est volontairement pas lu depuis le token. Il sera chargé depuis
PostgreSQL après identification du compte local. Les tokens d'accès doivent
rester courts ; la rotation des refresh tokens sera traitée avec le fournisseur
OIDC et ne sera jamais implémentée dans le mobile lui-même.

## Première route protégée

`POST /admin/invitations` exige successivement :

1. un Bearer token OIDC valide ;
2. un compte local actif lié par `oidcSubject` ;
3. le rôle `UNIVERSITY_ADMIN`.

Le token d'invitation est généré aléatoirement et seul son hash SHA-256 est
stocké. Le token brut sera transmis par un futur adaptateur d'e-mail et ne sera
jamais renvoyé par l'API.
