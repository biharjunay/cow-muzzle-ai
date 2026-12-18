# Model Training and Export

This document defines a reproducible research workflow. Exact hyperparameters and model choices should be selected through experiments rather than assumed in advance.

## 1. Environment

Use Python and a pinned virtual environment. PyTorch is the initial training framework. GPU acceleration is optional; a CPU-only baseline is possible but may train slowly.

Record Python, PyTorch, CUDA (if used), dataset version, source revision, and random seeds for each experiment.

## 2. Train the muzzle detector

1. Prepare images and bounding-box annotations.
2. Convert annotations to the chosen detector format.
3. Create session-aware train and validation splits.
4. Train a small YOLO-family model (benchmark YOLOv8n and YOLO11n or current supported equivalents).
5. Evaluate precision, recall, mAP at relevant IoU thresholds, and failure cases.
6. Inspect false positives, missed muzzles, and box quality across conditions.
7. Export the selected detector to a mobile-compatible format.

The detector must be evaluated independently from the recognition encoder. A good detector does not imply good identity recognition.

## 3. Train the identity encoder

Use only correctly labeled muzzle crops. Start with a mobile backbone such as MobileNetV3-small and an identity-aware objective.

Possible approaches:
- ArcFace-style angular-margin classification during training.
- Triplet loss or supervised contrastive learning.
- A combination, if justified by validation results.

The model should output an embedding rather than relying on a fixed cow-class output layer for deployment. Normalize embeddings before similarity matching.

Training considerations:
- Sample multiple identities and images per batch.
- Use identity-preserving augmentation: modest brightness/contrast changes, small rotations, and realistic scale/crop variation.
- Avoid augmentations that distort or erase the ridge/texture pattern.
- Handle class imbalance deliberately.
- Use early stopping and checkpoint selection based on identity-level validation metrics.

## 4. Export

A suggested path is PyTorch checkpoint → ONNX or TensorFlow-compatible conversion path → LiteRT model. Validate every conversion step; operator support and conversion tooling can change.

For each exported model, save:
- Model file and cryptographic checksum.
- Input tensor shape, data type, and layout.
- Color channel order and normalization constants.
- Output tensor shape and embedding dimension.
- Model and preprocessing version.
- Quantization method and representative calibration data description.

Do not assume a model is correct merely because conversion succeeds. Compare reference-framework and on-device outputs on the same test inputs.

## 5. Quantization

Benchmark float and quantized variants. Full integer quantization can reduce size and improve performance on supported hardware, but may affect similarity scores and ranking.

After quantization:
- Re-run identification metrics.
- Re-calibrate the unknown-rejection threshold.
- Compare top-1 and top-2 score distributions.
- Test on the actual Android devices.

## 6. Reproducibility

Store experiment configs, metrics, and model metadata. Keep large checkpoints and datasets out of ordinary Git history. Do not commit secrets, private farm images, or unlicensed research data.
