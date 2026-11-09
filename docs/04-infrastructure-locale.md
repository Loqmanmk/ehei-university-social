# Étape 4 — Infrastructure locale

## Services

- PostgreSQL 16 : données métier et historique des relations
- Redis 7 : cache, événements temporaires et support du temps réel

Les services sont déclarés dans `infra/docker-compose.yml`. Les données sont
persistées dans des volumes Docker nommés afin de ne pas disparaître à chaque
redémarrage des conteneurs.

## Configuration

Copier `.env.example` vers `.env` pour un environnement local. Le fichier `.env`
ne doit jamais être commité ni envoyé dans GitLab.

## Règles de sécurité locales

- les mots de passe de l'exemple sont uniquement destinés au développement local
- les environnements de staging et de production utiliseront des secrets GitLab
- aucune URL de base de données ne sera codée en dur dans TypeScript
- les conteneurs exposés localement ne constituent pas une configuration de production

## Vérification prévue

Une fois Docker démarré :

```text
docker compose --env-file .env -f infra/docker-compose.yml up -d
docker compose -f infra/docker-compose.yml ps
```

La connexion PostgreSQL et Redis sera intégrée dans l'étape suivante, après la
mise en place du schéma et des migrations.
