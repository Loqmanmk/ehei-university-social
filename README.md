# Réseau Social Universitaire

Application mobile privée destinée à une communauté universitaire : étudiants,
professeurs et administration peuvent se retrouver par filière et par classe,
échanger des messages et partager des informations dans un environnement sécurisé.

## Objectif du MVP

1. Authentifier les membres de l'université.
2. Représenter l'université, les filières et les classes.
3. Permettre à un étudiant d'appartenir à une seule filière et à plusieurs classes pédagogiques.
4. Permettre à un professeur d'administrer plusieurs classes et d'enseigner dans plusieurs filières.
5. Créer des espaces de discussion par classe et par filière.
6. Ajouter une messagerie privée et des notifications.
7. Fournir une modération et une traçabilité minimales.

## Stack prévue

- Flutter / Dart pour Android et iOS
- NestJS / TypeScript pour l'API
- PostgreSQL pour les données métier
- Redis pour le cache, les sessions techniques et les événements temps réel
- WebSocket pour la messagerie en direct
- Docker pour le développement et les environnements
- GitLab CI/CD pour les tests, scans et déploiements

## Principes

- sécurité dès la conception
- séparation claire des domaines métier
- API contractuelle et versionnée
- tests automatisés avant chaque fusion
- commits petits et compréhensibles
- observabilité et journalisation sans données sensibles
- accessibilité et expérience mobile cohérente

## Roadmap

- [ ] Étape 1 — cadrage fonctionnel et modèle métier
- [ ] Étape 2 — initialisation GitLab et conventions de développement
- [ ] Étape 3 — architecture backend et première API de santé
- [ ] Étape 4 — base de données et gestion des utilisateurs
- [ ] Étape 5 — structure université/filière/classe
- [ ] Étape 6 — application Flutter et authentification
- [ ] Étape 7 — espaces de discussion et messagerie temps réel
- [ ] Étape 8 — modération, notifications et sécurité avancée
- [ ] Étape 9 — tests, CI/CD, monitoring et déploiement
- [ ] Étape 10 — préparation Play Store et App Store

La prochaine implémentation sera l'étape 2, après validation du cadrage métier.
