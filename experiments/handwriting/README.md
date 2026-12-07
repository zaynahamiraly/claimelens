# Handwriting evaluation

This experiment runs entirely on the developer computer. It does not change
ClaimLens's active OCR engine or upload documents to an inference provider.
Public model weights are downloaded from Microsoft's Hugging Face repository.

Use a separate Python environment. The tested environment uses CPU PyTorch
2.15.0, torchvision 0.29.2, Transformers 4.57.6, SentencePiece 0.2.3 and
Protobuf 7.36.2 (needed by tokenizer conversion).
These are experimental dependencies, not additions to the FastAPI requirements.

Create a private JSON manifest outside the repository:

```json
[
  {
    "image": "example.jpg",
    "field": "patient_name",
    "box": [100, 200, 600, 280],
    "expected": "Example Person"
  }
]
```

Image paths are relative to the manifest. Boxes use pixel coordinates after EXIF
orientation. Each box must contain one text line. The expected transcription
must come from a human, not a previous model result. Omit it when uncertain.

```text
python experiments/handwriting/benchmark_lines.py PRIVATE_MANIFEST PRIVATE_REPORT
```

The report records original/contrast variants, inference time and case-insensitive
exact matches. Keep images, manifests, transcriptions and reports outside Git.
The console only prints sample numbers and match status.

These are **manually cropped recognition tests**, not end-to-end app accuracy.
A good result would still require automatic field localization, confidence and
disagreement handling, a holdout set, printed-document regression tests and
device latency checks before enabling it in ClaimLens. A prediction must never
be replaced with the expected answer to make a test pass.

The reference photos were also tested with PaddleOCR mobile/server models,
contrast enhancement, red-channel extraction and horizontal bands. These did
not reliably recover the confirmed handwritten names or dental totals. No such
preprocessing or larger Paddle model has been enabled by default.

TrOCR is intended for single-line handwritten images, rather than whole pages.
See the [Microsoft model card](https://huggingface.co/microsoft/trocr-small-handwritten).
