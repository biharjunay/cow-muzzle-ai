# Android Application Design

## 1. Goals

The Android app provides offline cow enrollment and identification. It should not require a server for the core workflow.

## 2. Suggested Flutter structure

```text
android-app/
├── lib/
│   ├── app/
│   │   ├── app.dart
│   │   └── router.dart
│   ├── core/
│   │   ├── camera/
│   │   ├── database/
│   │   ├── inference/
│   │   ├── storage/
│   │   └── errors/
│   ├── features/
│   │   ├── dashboard/
│   │   ├── cows/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── enrollment/
│   │   └── identification/
│   └── main.dart
├── assets/
│   └── models/
└── pubspec.yaml
```

This is a suggested organization; keep the initial implementation small and introduce abstractions as needed.

## 3. Main flows

### Enroll a cow

1. Enter a local cow tag/name.
2. Capture multiple muzzle images.
3. Run quality checks and muzzle detection.
4. Generate embeddings.
5. Review and save the enrollment locally.
6. Confirm the cow is available for offline matching.

### Identify a cow

1. Open camera capture.
2. Capture a sharp, sufficiently visible muzzle image.
3. Detect and crop the muzzle.
4. Generate the embedding.
5. Compare it with local templates.
6. Display a candidate only if the acceptance and ambiguity checks pass; otherwise show **Unknown** and explain how to recapture.

### Manage cows

Allow users to view, edit, export, and delete local cow records and templates. Make it clear whether optional source images are stored and how much device storage they use.

## 4. Inference integration

Use LiteRT-compatible Android inference. The Flutter layer can communicate with a native Android implementation through a platform channel if the selected runtime or camera integration requires it.

Keep preprocessing identical to training. Run inference away from the UI thread. Reuse interpreters when safe, release camera resources on lifecycle changes, and handle missing/corrupt model files explicitly.

## 5. Local persistence

Suggested tables:

**cows**
- id (local primary key)
- tag
- display_name
- notes
- created_at
- updated_at

**muzzle_templates**
- id
- cow_id (foreign key)
- embedding (binary or documented numeric encoding)
- embedding_dimension
- model_version
- preprocessing_version
- quality_score
- captured_at

**app_model_metadata**
- model_version
- detector_version
- embedding_version
- input_spec
- threshold_config_version

Use database migrations. Never compare embeddings created by incompatible encoder versions. If the model changes, re-embed stored reference images or guide the user through re-enrollment.

## 6. Offline and privacy behavior

- Bundle or securely install model files locally.
- Do not make network calls in the recognition path.
- Store private records in app-private storage.
- Provide explicit local backup/export and deletion.
- Do not upload biometric images or embeddings without clear user action and consent.

## 7. UX and failure handling

Explain capture guidance in plain language. Distinguish:
- No muzzle detected.
- Muzzle detected but image quality is insufficient.
- No enrolled cow matches.
- Several candidates are too close to distinguish.
- Model unavailable or incompatible.

Avoid displaying a confident identity when the system has rejected the match. Offer recapture guidance rather than silently selecting the nearest cow.

## 8. Device validation

Test on the actual Android versions and phone hardware expected on the farm. Measure memory, latency, battery, camera lifecycle behavior, and performance after extended use.
