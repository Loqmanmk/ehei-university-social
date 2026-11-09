# Étape 10 — Bootstrap de l'administrateur initial

Le script `backend/scripts/bootstrap-admin.ts` crée ou met à jour :

- l'unique université du MVP ;
- le premier compte `UNIVERSITY_ADMIN`.

Il identifie le compte par `BOOTSTRAP_ADMIN_OIDC_SUBJECT`, jamais par un mot de
passe local. Les variables doivent être injectées temporairement dans un shell
sûr ou dans un secret GitLab ; il ne faut pas modifier `.env.example` avec de
vraies valeurs.

Exemple local :

```powershell
$env:DATABASE_URL='postgresql://university_social:change-me-locally@localhost:55432/university_social?schema=public'
$env:BOOTSTRAP_UNIVERSITY_NAME='EHEI'
$env:BOOTSTRAP_ADMIN_EMAIL='admin@ehei.example'
$env:BOOTSTRAP_ADMIN_OIDC_SUBJECT='subject-fourni-par-le-provider'
$env:BOOTSTRAP_ADMIN_FIRST_NAME='University'
$env:BOOTSTRAP_ADMIN_LAST_NAME='Administrator'
npm run db:bootstrap-admin
```

Le script est idempotent : le relancer met à jour le compte identifié par son
subject OIDC sans créer un doublon.

## Acceptation d'une invitation

`POST /invitations/accept` exige un token OIDC valide et le token d'invitation.
Le serveur compare l'e-mail OIDC à l'e-mail invité, puis crée le compte et
marque l'invitation comme acceptée dans une transaction unique.
