# Étape CI backend

La pipeline `.gitlab-ci.yml` vérifie automatiquement la branche backend :

1. installation reproductible avec `npm ci` ;
2. tests Jest ;
3. compilation NestJS.

La pipeline ne publie pas encore en production. Le déploiement sera ajouté
après la configuration des secrets OIDC, PostgreSQL managé, Redis et des
environnements staging/production.

La branche frontend ajoute également `flutter analyze`, `flutter test` et une
compilation APK debug dans l'image Flutter de CI.
