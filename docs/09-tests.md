# Étape 12 — Tests automatisés

Les premiers tests unitaires couvrent le service d'acceptation des invitations.
Ils vérifient notamment la transaction, le hash du token, la correspondance de
l'e-mail, l'expiration et la prévention des doublons.

Commande :

```text
npm test -- --runInBand
```

Les tests de contrôleurs et les tests d'intégration PostgreSQL seront ajoutés
après la mise en place d'un environnement de test isolé.
