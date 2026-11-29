# Étape frontend 1 — Installation et vérification

## Outils

- Flutter SDK stable
- VS Code avec les extensions Flutter et Dart
- Android Studio avec Android SDK et Android Emulator
- un émulateur Android ou un téléphone Android réel

## Vérification locale

Depuis la racine du projet :

```powershell
flutter doctor
flutter devices
cd frontend
flutter pub get
flutter analyze
flutter test
flutter run
```

## État de cette étape

Le code Flutter initial et un test widget sont présents dans `frontend/`.
Le formatage Dart a été vérifié. L'exécution de `flutter test` reste à faire
sur une machine où le wrapper Flutter termine correctement son initialisation.

Chaque future étape frontend devra passer `flutter analyze`, `flutter test` et
un test manuel sur émulateur ou téléphone avant commit et push sur `frontend`.
