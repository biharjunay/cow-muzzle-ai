# Evaluation Protocol

A biometric identification system must be evaluated for both correct identification and safe rejection of unknown cattle.

## 1. Detection metrics

Report:
- Precision and recall.
- mAP at IoU 0.50 and, where useful, across 0.50:0.95.
- Miss rate by lighting, pose, device, and occlusion.
- Crop quality and failure examples.

## 2. Identification metrics

For enrolled identities, report:
- Top-1 and Top-k identification accuracy.
- Rank-1 identification rate.
- Per-cow accuracy and macro averages.
- Confusion matrix.
- Performance by capture session, device, lighting, and pose.

Avoid reporting only aggregate accuracy; it can hide poor performance for specific animals or conditions.

## 3. Open-set recognition

The app must reject a query when the animal is not enrolled or evidence is insufficient.

Report:
- False Acceptance Rate (FAR): unknown or incorrect identities accepted as a known cow.
- False Rejection Rate (FRR): genuine enrolled cow queries rejected.
- True Acceptance Rate (TAR) at stated FAR values.
- ROC or DET curves where applicable.
- Unknown-rejection performance on identities completely excluded from enrollment.

Select similarity and top-two margin thresholds using validation data. Freeze them before final test evaluation. Thresholds may need recalibration after model quantization or camera/preprocessing changes.

## 4. Test protocols

Use separate protocols for:

1. **Known-cow identification:** each test cow has enrollment templates, and query images come from later sessions.
2. **Unknown-cow rejection:** test identities have no enrollment templates.
3. **New enrollment:** add a cow after model training and verify it can be identified without retraining.
4. **Robustness:** evaluate changes in pose, lighting, blur, moisture, dirt, and camera hardware.
5. **Device performance:** measure latency, memory, battery impact, model size, and thermal behavior on target phones.

Prevent image/session leakage between enrollment, training, validation, and test according to each protocol.

## 5. On-device performance

Measure end-to-end time, not only neural-network inference:
- Camera capture and image conversion.
- Detection.
- Crop and preprocessing.
- Embedding inference.
- Local database lookup and matching.
- UI result display.

Record phone model, Android version, runtime version, delegate/backend, input resolution, and quantization type.

## 6. Release criteria

Define acceptable FAR, FRR, latency, and minimum per-condition performance with farm stakeholders before field deployment. There is no universal accuracy threshold that guarantees suitability for every farm. If quality is poor or the match is ambiguous, the application should ask for another capture or return **Unknown**.
