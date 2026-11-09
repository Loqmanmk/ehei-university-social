# Étape 3 — Architecture initiale

## Décision

Le projet commence avec un backend modulaire unique. Les modules métier sont
isolés afin de pouvoir être extraits en microservices lorsque cela devient utile.

```text
mobile/
backend/
  src/
    modules/
      health/
      identity-access/
      university-structure/
      profiles-enrolments/
      spaces-posts/
      chat-messaging/
      notifications/
      moderation-audit/
docs/
```

## Première tranche livrée

- projet backend TypeScript/NestJS
- démarrage de l'application
- endpoint `GET /health`
- séparation du module de santé
- configuration stricte TypeScript

## Règles de développement

- chaque module possède ses propres contrôleurs, cas d'usage et tests
- aucun accès direct à la base de données depuis un contrôleur
- validation des entrées côté serveur
- erreurs et permissions traitées explicitement
- aucun secret dans Git
- une fonctionnalité = une petite merge request

## Prochaine tranche

Ajouter la configuration d'environnement, Docker Compose pour PostgreSQL et
Redis, puis le premier module `identity-access` avec invitations administratives.
