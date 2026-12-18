# Cow Muzzle AI

Offline cattle identification using muzzle-pattern biometrics on Android.

**Status:** Flutter UI prototype and initial ML training pipeline are implemented on the `feature/cow-identification-and-ml-pipeline` branch. Trained model weights and production accuracy claims are not included yet.

## Project goal

Identify an individual cow from a photograph or live camera frame of its muzzle, with inference performed locally on an Android device. The application should work without an internet connection after installation and model setup.

## Proposed pipeline

1. **Muzzle detection** — locate the muzzle region in the camera image.
2. **Preprocessing** — crop, align, and normalize the detected muzzle.
3. **Identity embedding** — encode the muzzle texture into a compact feature vector.
4. **Local matching** — compare the vector with enrolled cow templates using cosine similarity.
5. **Unknown rejection** — return “Unknown” when the best match is below a validated threshold.

A metric-learning embedding model is preferred over a fixed N-class classifier so new cattle can be enrolled by adding local templates, without retraining the entire identity model.

## Proposed technology

| Area | Initial choice |
|---|---|
| Model development | Python, PyTorch |
| Muzzle detector | Small YOLO-family detector (benchmark YOLOv8n / YOLO11n) |
| Identity encoder | MobileNetV3-small or another mobile backbone with metric learning / ArcFace-style objective |
| Android app | Flutter |
| Camera | Flutter camera plugin / Android CameraX integration |
| On-device inference | LiteRT (TensorFlow Lite runtime) |
| Local database | SQLite (for example, Drift) |
| Similarity | L2-normalized embeddings + cosine similarity |

These are starting candidates, not final commitments. Benchmark accuracy, model size, latency, and device compatibility before selecting production models.

## Repository layout

```text
cow-muzzle-ai/
├── android-app/              # Flutter application
├── ml/
│   ├── data/                 # Dataset manifests; keep raw images out of Git
│   ├── detection/             # Muzzle detector training and export
│   ├── recognition/           # Embedding model training and export
│   ├── evaluation/            # Metrics and experiment scripts
│   └── configs/
├── docs/
│   ├── ARCHITECTURE.md
│   ├── DATASET.md
│   ├── TRAINING.md
│   ├── EVALUATION.md
│   └── ANDROID_APP.md
├── models/                   # Exported model artifacts; large files via Git LFS/releases
├── .gitignore
└── README.md
```

## Development roadmap

- [ ] Define data collection and consent process.
- [ ] Collect and annotate representative muzzle images.
- [ ] Establish cow-disjoint and session-disjoint train/validation/test splits.
- [ ] Train and evaluate muzzle detector.
- [ ] Train and evaluate identity embedding model.
- [ ] Validate unknown-cow rejection and threshold calibration.
- [ ] Export and benchmark quantized on-device models.
- [ ] Build offline enrollment and identification flows in Flutter.
- [ ] Test across Android devices and real farm conditions.

## Important limitations

Muzzle appearance can vary with lighting, pose, focus, dirt, moisture, age, and camera quality. Images from the same capture session must not leak across training and test splits. Report results on cows and sessions not used for training, and do not present a match as certain unless validation supports it.

## Implementation

- Flutter app: `cow_muzzle/` — dashboard, cow registration prototype, camera/gallery image selection, and identification placeholder.
- ML workspace: `ml/` — MobileNetV3 + ArcFace embedding trainer, ONNX export utility, and optional YOLO11n muzzle detector training.
- Start with the [ML training guide](ml/README.md), then follow the [Android app guide](docs/ANDROID_APP.md).

The current Flutter cow records are in-memory prototype data. Recognition is intentionally disabled until real detector and embedding model files are trained, converted, validated, and integrated. The app currently selects a still image; it is not a continuous live-camera inference implementation.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Dataset collection and annotation](docs/DATASET.md)
- [Model training and export](docs/TRAINING.md)
- [Evaluation protocol](docs/EVALUATION.md)
- [Android application design](docs/ANDROID_APP.md)

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
