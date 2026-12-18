# System Architecture

## 1. Requirements

The system identifies enrolled cattle from muzzle texture using an Android phone. After the app and model files are installed, core capture, enrollment, inference, and matching must work offline.

Primary requirements:

- Detect and crop a muzzle from a camera frame.
- Convert a usable crop into a fixed-length identity embedding.
- Match against locally enrolled cattle.
- Reject low-confidence or out-of-distribution inputs as **Unknown**.
- Enroll a new cow without retraining the model.
- Keep images, metadata, and embeddings on-device by default.

## 2. Inference pipeline

```text
Camera / Gallery
      |
      v
Image quality checks
      |
      v
Muzzle detector
      |
      v
Crop + resize + normalization
      |
      v
Identity embedding encoder
      |
      v
L2-normalized feature vector
      |
      v
Cosine similarity against local templates
      |
      v
Threshold + ambiguity checks
      |
      +---- accepted ----> Cow profile
      |
      +---- rejected ----> Unknown / recapture
```

### Stage A — detection

Use a compact YOLO-family model to localize the muzzle. The detector should return a bounding box and confidence score. A low detector score, heavily occluded muzzle, or crop too small for reliable texture should trigger a recapture prompt rather than recognition.

### Stage B — preprocessing

- Expand the detected box slightly to preserve useful muzzle boundaries.
- Clamp the crop to image bounds.
- Resize to the recognition model's required input dimensions.
- Apply exactly the same color, scaling, and normalization steps used during training.
- Optionally assess blur, exposure, and crop coverage before inference.

Avoid aggressive geometric or color transformations that erase identity texture.

### Stage C — identity embedding

The recognition encoder maps a muzzle crop to a compact vector. Train it with an identity-aware objective such as ArcFace or another metric-learning loss. L2-normalize the output before comparison.

A mobile backbone such as MobileNetV3-small is a practical starting point. Compare alternatives using held-out cattle and real-device benchmarks.

### Stage D — local matching

For query embedding (q) and enrolled template (t_i), calculate cosine similarity:

[
s(q,t_i)=rac{q\cdot t_i}{\|q\|\|t_i\|}
]

For normalized vectors, this is their dot product. A simple first version compares against every stored template. Aggregate multiple templates per cow using a validated strategy such as maximum similarity or a representative centroid.

Return a cow only when:
- the top score exceeds a validation-calibrated threshold; and
- the margin between the top and second candidate is sufficient.

Otherwise return **Unknown** or request another image. Thresholds must be learned from validation data, not guessed.

## 3. Enrollment

1. Capture several quality-checked muzzle images across different moments and poses.
2. Detect and crop the muzzle.
3. Generate embeddings with the same preprocessing and encoder used for recognition.
4. Store the cow profile and its templates locally.
5. Optionally capture additional templates later to represent natural variation.

Do not enroll low-quality images simply to increase template count. Provide a way to review and remove incorrect enrollment records.

## 4. Offline data design

Suggested local entities:

- **Cow:** stable local ID, human-readable tag/name, optional notes, created timestamp.
- **MuzzleTemplate:** cow ID, embedding bytes, model version, capture timestamp, quality metadata.
- **Capture:** optional image path and capture metadata, subject to the farm's retention policy.
- **ModelMetadata:** model version, input dimensions, embedding dimension, preprocessing version, threshold configuration.

Store embeddings as compact float arrays or a documented quantized representation. Version templates with the encoder; embeddings from incompatible model versions must not be compared. When changing the encoder, re-embed retained enrollment images or require re-enrollment.

## 5. Android deployment

Recommended initial stack:

- Flutter UI and application logic.
- Camera plugin with Android CameraX-backed capture.
- LiteRT for local model inference.
- SQLite via Drift for profiles and templates.
- App-private storage for optional reference images and model files.

Keep model execution off the UI thread. Reuse interpreter instances where supported, manage camera lifecycle carefully, and avoid running recognition on every preview frame initially. A capture-then-identify workflow is easier to validate and more power-efficient.

## 6. Privacy and reliability

- No network request is required for identification.
- Keep biometric images and templates in app-private storage.
- Explain data collection to farm operators and obtain appropriate consent.
- Provide local export, backup, and deletion workflows.
- Treat the system as decision support until field validation demonstrates dependable performance.
