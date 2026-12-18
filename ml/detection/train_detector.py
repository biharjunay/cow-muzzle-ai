"""Train a small muzzle detector using YOLO11n.

Dataset annotations must use the Ultralytics YOLO detection format:
  images/train, images/val
  labels/train, labels/val
Each label row: class_id x_center y_center width height (normalized 0..1).
Use one class only: muzzle.
"""
import argparse
from pathlib import Path
from ultralytics import YOLO

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", default="detection/data.yaml")
    parser.add_argument("--weights", default="yolo11n.pt")
    parser.add_argument("--epochs", type=int, default=100)
    parser.add_argument("--image-size", type=int, default=640)
    parser.add_argument("--batch-size", type=int, default=16)
    parser.add_argument("--device", default=None, help="e.g. 0 for CUDA, cpu for CPU")
    args = parser.parse_args()

    data = Path(args.data)
    if not data.exists():
        raise FileNotFoundError(f"Dataset config not found: {data}")
    model = YOLO(args.weights)
    model.train(
        data=str(data),
        epochs=args.epochs,
        imgsz=args.image_size,
        batch=args.batch_size,
        device=args.device,
        project="artifacts/detection",
        name="muzzle-yolo11n",
        patience=20,
        pretrained=True,
    )

if __name__ == "__main__":
    main()
