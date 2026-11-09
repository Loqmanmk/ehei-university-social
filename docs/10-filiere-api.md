# Étape 13 — API des filières

## Route

`POST /admin/filieres`

La route exige :

1. un token OIDC valide ;
2. un compte local actif ;
3. le rôle `UNIVERSITY_ADMIN`.

Le `universityId` n'est jamais accepté dans le body. Il est pris depuis le
compte authentifié afin d'empêcher la création de données dans une autre
université.

Le code est normalisé en majuscules et doit être unique dans l'université.
