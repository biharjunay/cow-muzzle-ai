# Muzzle detection dataset

This stage detects the muzzle in a full camera image. It is separate from the identity embedding model.

## Dataset format

Annotate a bounding box around the visible muzzle. Use one class, `muzzle`, and normalized YOLO labels:

`class_id x_center y_center width height`

Example structure:

```text
your-dataset/
├── images/
│   ├── train/
│   └── val/
└── labels/
    ├── train/
    └── val/
```

Create a local `data.yaml` using the example file. Do not commit private farm images or labels unless they are intended to be public.

## Train

Install optional detector dependencies:

```bash
pip install -r requirements-detection.txt
python detection/train_detector.py --data detection/data.yaml --epochs 100 --image-size 640
```

The best weights are written under `ml/artifacts/detection/` by Ultralytics. Evaluate recall and missed detections on different cows, capture sessions, poses, and lighting conditions. Review false positives manually.

## Licensing

Ultralytics packages and pretrained YOLO weights have licensing terms separate from this repository's MIT license. Review the current Ultralytics license and model-weight terms before using or distributing the detector in a commercial or closed-source application. If those terms do not fit the project, select another detector with a compatible license.
