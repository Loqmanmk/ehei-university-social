# Étape 2 — Modèle de domaine initial

## Structure métier

```text
Université
└── Filières
    └── Classes pédagogiques
        ├── 1 professeur administrateur
        └── plusieurs étudiants inscrits
```

Un étudiant possède une filière active, mais peut être inscrit dans plusieurs
classes pédagogiques de cette filière. Ainsi, un même étudiant peut suivre une
classe DevOps et une classe Frontend avec deux professeurs différents.

## Entités principales

### University

- `id`
- `name`
- `status`

Le MVP ne contient qu'une université, mais l'entité est conservée pour éviter
de rendre le modèle impossible à étendre plus tard.

### User

- `id`
- `email`
- `firstName`
- `lastName`
- `role`: `STUDENT`, `PROFESSOR`, `UNIVERSITY_ADMIN`
- `status`
- `createdAt`
- `updatedAt`

### Filiere

- `id`
- `universityId`
- `name`
- `code`
- `status`

Une filière possède plusieurs classes pédagogiques.

### StudentFiliereMembership

- `studentId`
- `filiereId`
- `startedAt`
- `endedAt`
- `reason`
- `validatedBy`

Cette entité conserve l'historique des changements exceptionnels de filière.
Une seule relation peut être active pour un étudiant à un instant donné.

### ClassGroup

- `id`
- `filiereId`
- `name`
- `code`
- `academicYear`
- `professorAdminId`
- `status`

Il s'agit d'une classe pédagogique, par exemple `DevOps`, `Frontend` ou
`Bases de données`. Chaque classe possède un professeur administrateur.

### ClassEnrollment

- `classGroupId`
- `studentId`
- `enrolledAt`
- `endedAt`
- `status`

Cette relation plusieurs-à-plusieurs permet à un étudiant de suivre plusieurs
classes et à une classe de contenir plusieurs étudiants.

### AdministrativeInvitation

- `id`
- `email`
- `role`
- `universityId`
- `tokenHash`
- `expiresAt`
- `acceptedAt`
- `createdBy`

Le lien d'invitation est à usage unique. Le serveur ne conserve jamais le token
en clair, uniquement son empreinte cryptographique.

## Permissions initiales

| Action | Étudiant | Professeur admin de la classe | Admin université |
|---|---:|---:|---:|
| Lire une classe où il est inscrit | Oui | Oui | Oui |
| Publier dans cette classe | Oui, selon règles | Oui | Oui |
| Supprimer un message de la classe | Non | Oui | Oui |
| Inscrire un étudiant à une classe | Non | Oui, selon politique validée | Oui |
| Changer la filière d'un étudiant | Non | Non | Oui |
| Envoyer une invitation | Non | Non | Oui |

Les permissions seront toujours vérifiées par l'API, jamais uniquement par
l'interface mobile.

## Décisions provisoires

- Une classe pédagogique appartient à une seule filière.
- Un professeur administrateur est obligatoire pour une classe active.
- Les inscriptions et changements de filière sont historisés, jamais écrasés.
- Les invitations administratives seront probablement envoyées par e-mail avec
  un lien à usage unique et une date d'expiration.
- Les noms techniques seront en anglais dans le code et les libellés utilisateur
  pourront être en français.

## Prochaine étape

Transformer ce modèle en schéma PostgreSQL et en modules NestJS, après validation
des règles d'inscription d'un étudiant à une classe.
