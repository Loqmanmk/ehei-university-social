# Étape 9 — Migration initiale

La migration versionnée se trouve dans :

`backend/prisma/migrations/20261109160000_initial_university_structure/migration.sql`

Elle crée les enums, les sept tables métier, les index et les clés étrangères
du modèle universitaire initial.

## État local

La migration a été appliquée à PostgreSQL Docker local et les tables ont été
vérifiées avec `psql`.

Le Schema Engine Prisma ne fonctionnant pas dans l'environnement actuel, cette
migration SQL a été exécutée explicitement. Avant le déploiement staging, il
faudra enregistrer cette migration dans l'historique Prisma avec
`prisma migrate resolve --applied 20261109160000_initial_university_structure`,
puis utiliser exclusivement `prisma migrate deploy` dans GitLab CI/CD.

Aucune commande de reset ou de suppression de données n'a été utilisée.
