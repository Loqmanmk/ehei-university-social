# Étape 5 — Schéma initial PostgreSQL

Le schéma Prisma se trouve dans `backend/prisma/schema.prisma`.

## Relations principales

```text
University 1──N Filiere 1──N ClassGroup N──N User
                         │          │
                         │          └── 1 professeur administrateur
                         └── historique des appartenances étudiant
```

## Décisions importantes

- l'e-mail est unique à l'intérieur de l'université
- les inscriptions étudiant-classe sont une relation plusieurs-à-plusieurs
- l'historique de filière n'est pas écrasé lors d'un changement exceptionnel
- les invitations stockent uniquement `tokenHash`, jamais le token en clair
- les classes ont un professeur administrateur obligatoire
- les contraintes de rôle métier seront vérifiées dans les cas d'usage backend

## Migration suivante

Après installation des dépendances, exécuter :

```text
npm run db:validate
npm run db:generate
npm run db:migrate:dev -- --name initial-university-structure
```

La prochaine fonctionnalité sera l'invitation administrative, avec token à
usage unique, expiration et validation côté serveur.

La connexion Prisma est encapsulée par `PrismaService` dans
`backend/src/database`. Aucun contrôleur ne doit instancier directement
`PrismaClient`.
