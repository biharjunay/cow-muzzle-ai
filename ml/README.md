# ML training

This is a trainable muzzle identity embedding baseline; no trained weights or detector are included.

## Dataset

Place **cropped muzzle images** (not full cow photos) in:
```
ml/data/muzzle_crops/
  train/cow_001/*.jpg
  train/cow_002/*.jpg
  val/cow_001/*.jpg
  val/cow_002/*.jpg
```
Train and validation need identical identity folders. Split by capture session to prevent near-duplicate leakage; keep a separate final test set. See [dataset guide](../docs/DATASET.md).

## Install and train

Python 3.10–3.12 is recommended. From `ml/`:
```bash
python -m venv .venv
# Windows: .venv\\Scripts\\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python recognition/train_embedding.py --data data/muzzle_crops --epochs 30 --batch-size 16
```
Install the PyTorch build appropriate for CPU/CUDA. CPU works but may be slow. The first run may download pretrained MobileNetV3 weights. Best checkpoint: `artifacts/muzzle_embedding_best.pt`.

The validation score is a closed-set training diagnostic, not proof of new-cow recognition or unknown rejection.

## Export

```bash
python recognition/export_onnx.py --checkpoint artifacts/muzzle_embedding_best.pt
```
ONNX is intermediate, not the Android model. Convert through a supported LiteRT/TFLite workflow, compare outputs against PyTorch, and re-evaluate after quantization.

## Separate detector stage

This trainer expects a cropped muzzle. It does not locate a muzzle in a full camera image. Train a separate detector from bounding-box annotations, then chain detector → crop/preprocess → embedding encoder. Verify detector license and mobile runtime support.

Evaluate Rank-1, TAR at fixed FAR, FAR/FRR, unknown-cow rejection, and phone latency. Calibrate similarity and top-two margin thresholds on validation only. Return **Unknown** when evidence is insufficient.
