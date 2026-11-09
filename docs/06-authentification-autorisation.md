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
n'est pas encore branché. La prochaine tranche ajoutera l'adaptateur OIDC/JWT,
les tokens courts et la rotation des refresh tokens avant toute route sensible.
