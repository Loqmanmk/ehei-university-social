# Étape 1 — Cadrage métier

## Acteurs

### Étudiant

- possède un compte universitaire
- appartient à une seule filière
- peut être inscrit à plusieurs classes pédagogiques de cette filière
- consulte les espaces autorisés
- échange avec les membres autorisés
- signale un contenu ou un utilisateur

### Professeur

- possède un compte universitaire
- peut administrer plusieurs classes pédagogiques
- peut enseigner dans plusieurs filières
- publie dans les espaces de ses classes ou filières
- peut contacter les étudiants selon les règles de l'université

### Administration

- gère les filières, classes et affectations
- gère les comptes et les rôles
- modère les contenus et les signalements
- consulte les journaux d'audit nécessaires

## Règles métier initiales

1. Un étudiant ne peut avoir qu'une filière active à la fois.
2. Un étudiant peut être inscrit à plusieurs classes pédagogiques de sa filière.
3. Une filière peut contenir plusieurs classes pédagogiques.
4. Une classe possède un professeur administrateur responsable de cet espace.
5. Un professeur peut administrer plusieurs classes en même temps.
6. Un étudiant peut avoir plusieurs professeurs via ses différentes classes.
7. Un professeur peut enseigner dans plusieurs filières.
8. Un espace de classe est visible par les étudiants inscrits, son professeur administrateur et l'administration autorisée.
9. La suppression des messages est réservée à l'administrateur de l'université et au professeur administrateur de la classe concernée.
10. Un changement de filière est exceptionnel, validé par l'administration et conservé dans l'historique.
11. Toutes les permissions sont contrôlées côté serveur ; l'application mobile ne fait jamais seule autorité.
12. Les actions sensibles sont journalisées sans stocker de secrets ni de contenu inutilement sensible.

## Périmètre MVP

### Inclus

- inscription ou invitation universitaire
- connexion et récupération de compte
- profil minimal
- filières et classes
- affectations étudiants/professeurs
- espaces de discussion
- messagerie privée de base
- notifications push
- signalement et blocage

### Reporté après MVP

- appels audio/vidéo
- marketplace universitaire
- calendrier avancé et gestion des absences
- recommandation algorithmique
- intégration complète avec les systèmes SI de chaque établissement

## Questions à valider avant le modèle de données

- L'application concerne-t-elle une seule université au départ ou plusieurs établissements ?
- Les invitations administratives seront-elles envoyées par e-mail, par lien à usage unique, ou par les deux ?
- Une classe pédagogique est-elle rattachée à une seule filière ?
- Les étudiants peuvent-ils rejoindre une classe uniquement sur invitation du professeur ou aussi par validation administrative ?

## Décision technique provisoire

Nous commencerons par un backend modulaire unique avec des frontières explicites :

- Identity & Access
- University Structure
- Profiles, Enrolments & Memberships
- Spaces & Posts
- Chat & Messaging
- Notifications
- Moderation & Audit

Cette structure prépare une extraction ultérieure en microservices lorsque la charge,
les équipes ou les contraintes de déploiement le justifieront.
