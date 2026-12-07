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

## Dataset preparation and local training

The private working dataset is stored under the developer's local ClaimLens
runtime directory, not this repository. It currently contains eight labelled
field candidates from four photographs representing three documents. Two photos
are duplicates of the same dental document. Conservative provider-based writer
grouping yields two groups; the actual writer identities need confirmation.

Training manifests also require `id`, `document_id`, `writer_group`,
`crop_verified` and `label_verified` on every row. `expected` is the verbatim
text visible in the crop. A canonical patient identity can be recorded separately
as `patient_identity`; it must not substitute for text absent from the image.
Leave unknown literal labels unverified. Do not invent missing dates or totals.

```text
python experiments/handwriting/dataset.py PRIVATE_MANIFEST
python experiments/handwriting/dataset.py PRIVATE_MANIFEST --split-output PRIVATE_SPLITS
python experiments/handwriting/train_lines.py PRIVATE_SPLITS PRIVATE_MODEL_DIRECTORY
python experiments/handwriting/benchmark_lines.py PRIVATE_SPLITS PRIVATE_TEST_REPORT --model PRIVATE_MODEL_DIRECTORY/best --split test
```

The split builder groups all samples of a writer into the same partition and
keeps repeated document photos together. Byte-identical images assigned to
different groups are rejected. Visually different duplicate photographs still
need the correct shared document ID; the tool cannot infer all duplicates.
Ten independent writer groups, verified crops/transcriptions and examples of
every field in each split are required for this experiment. This threshold is an
engineering guard against a trivially small experiment, not statistical proof
of adequate data or a guarantee of accuracy.

The training script uses CPU, batch size one, a fixed seed, AdamW and gradient
clipping. It selects the best saved checkpoint by validation loss. Held-out test
images are never loaded for training or checkpoint selection. Run the original
model and candidate on the same untouched test partition before considering any
production change. Field-wise exact match matters in addition to loss. Split
counts and timing must be reported alongside results.

Current data does **not** meet the training guard. Full optimization has not been
run, and the optimizer path has only a syntax check; automated checks cover
group leakage, review requirements and rejection of insufficient datasets.
The private crops have been inspected, but three name-line transcriptions still
require clarification of literal wording/order. None of the experimental scripts
modifies the active API model or deploys a checkpoint automatically.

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
