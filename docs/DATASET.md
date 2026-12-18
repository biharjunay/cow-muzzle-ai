# Dataset Collection and Annotation

The dataset determines whether the model will generalize to real farm use. Capture variation deliberately and maintain traceable metadata.

## 1. Collection plan

For every cow, collect multiple usable images across:

- Different capture sessions and days.
- Slightly different muzzle angles and distances.
- Indoor/outdoor and varied lighting.
- Different phone cameras, where possible.
- Natural variation in moisture and surface cleanliness.

A starting pilot target might be 20–50 usable images per cow across multiple sessions. This is only a planning target: the required quantity depends on variation, number of animals, and measured learning curves.

Prioritize diversity and image quality over near-duplicate bursts. Include difficult but realistic conditions, and record when an image is unsuitable.

## 2. Capture guidance

- Fill enough of the frame with the muzzle to preserve texture.
- Keep the muzzle in focus and avoid motion blur.
- Avoid clipping important parts of the muzzle.
- Capture more than one pose, but do not force unsafe handling of an animal.
- Record capture session, device, lighting/condition, and animal identifier.
- Keep original images unchanged; create derived crops in a separate pipeline.

## 3. Annotation

For detection, annotate a bounding box around the visible muzzle. Define one consistent policy for partial visibility and occlusion.

For recognition, assign each image a stable cow identity label. Do not use a temporary row number that may change when data is reorganized.

Suggested manifest columns:

| Field | Meaning |
|---|---|
| image_path | Relative path to original image |
| cow_id | Stable animal identity |
| session_id | Capture session identifier |
| captured_at | Timestamp, if available |
| device_id | Camera/device label |
| split | train, validation, or test |
| bbox_x, bbox_y | Top-left box coordinate |
| bbox_width, bbox_height | Box dimensions |
| quality | Optional quality label |
| notes | Occlusion, blur, lighting, etc. |

Keep personal or farm-sensitive metadata out of public datasets unless sharing is authorized.

## 4. Data splits and leakage prevention

Do not randomly split individual images if near-duplicates or images from the same session can land in multiple splits.

Use at least two evaluation views:

1. **Session-disjoint:** training and test images come from different capture sessions.
2. **Cow-disjoint (generalization):** test identities are absent from training, useful for measuring embedding behavior on newly enrolled cattle.

For enrolled-cow identification, also test a realistic protocol where each test cow has enrollment templates from earlier sessions and query images from later sessions.

Freeze the split manifest and record its version. Never tune thresholds on the final test set.

## 5. Dataset quality review

Check:

- Correct cow identity and no duplicate identity aliases.
- Valid image files and readable dimensions.
- Bounding boxes fit image boundaries.
- Muzzle is visible and sufficiently detailed.
- No accidental labels or filenames reveal the answer in evaluation.
- Class imbalance and per-cow image counts.
- Distribution of sessions, devices, and conditions.

## 6. Public datasets and research

Public cattle biometric datasets and papers can help establish baselines, but verify their license, access conditions, annotation format, and suitability before use. Do not assume that a research dataset represents the breed, environment, or phone cameras in the target farm.

## 7. Data handling

Raw images and large processed datasets should not be committed to Git. Keep a manifest and documented acquisition procedure in the repository. Use access-controlled storage for private data and Git LFS or release assets only for model artifacts that are appropriate to publish.
