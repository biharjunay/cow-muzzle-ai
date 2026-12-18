# Muzzle ID — Flutter app

Flutter Android application prototype for offline cattle muzzle identification.

## Run locally

```bash
cd cow_muzzle
flutter pub get
flutter run
```

## Current screens

- Home dashboard and herd overview.
- Identify screen with camera capture and gallery image selection.
- My cows screen with a simple cow registration form.

Cow records currently live in memory and reset when the app restarts. The identification action is deliberately disabled behind an explanatory message until trained detector and embedding models are added. No fake identification result is displayed.

## AI integration status

The app currently captures/selects an image only. It does not yet perform muzzle detection or biometric matching. Train the models using the [ML guide](../ml/README.md), convert them to LiteRT-compatible artifacts, and then implement the local inference and SQLite template storage layers.
