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
runtime directory, not this repository. It currently contains eleven labelled
field candidates from six photographs representing four documents. Two photos
are duplicates of the same dental document. Grouping also keeps two versions
of another prescription together; the newer
photo contains an added handwritten total. Conservative provider-based writer
grouping yields three groups; the actual writer identities need confirmation.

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

Current data does **not** meet the normal training guard. An explicitly flagged
`--exploratory` mode permits at least three groups and nonempty splits with
incomplete field coverage. It retains review and leakage checks and marks the
result as not ready for deployment. A five-epoch CPU trial has run successfully:
three training lines from one document, two total crops from duplicate photos
of a second document for validation, and one name crop from a third document
for a held-out test. Baseline and fine-tuned models both failed the test name's
literal exact match in original/contrast variants. These variants are not two
independent test documents. This trial supplies no evidence of improved medical
handwriting accuracy, and its checkpoint has not been enabled in the API.
On the subsequently supplied version of the held-out prescription, baseline
TrOCR read the isolated numeric total correctly in its original variant, but
failed its name and contrast-variant total. The fine-tuned checkpoint failed both
fields. This is a manual-crop test, not automatic whole-document extraction.

Automated checks cover group leakage, review requirements and rejection of
insufficient datasets. The private crops have been inspected, but three name-line transcriptions still
require clarification of literal wording/order. None of the experimental scripts
modifies the active API model or deploys a checkpoint automatically.

## Public training data

`fetch_rimes.py PRIVATE_DIRECTORY` downloads the official RIMES 2011 line
release from Zenodo, checks its size and publisher checksum, and saves source
metadata and provenance outside Git. This French correspondence dataset has
public line transcriptions and supplied train/validation/test partitions. Its
licence is **CC-BY-NC-4.0**: use for non-commercial dissertation research;
commercial deployment requires a separate licence review. It is not a medical
prescription dataset. Preserve the official partitions and report medical tests
separately. A bounded public-data fine-tuning pilot has now run; it regressed
recognition and was rejected. See [the measured results](public-pilot-2026-12-07.md).

For public line training, pass `--rimes-archive OFFICIAL_ARCHIVE` to
`train_lines.py`. The manifest must come from the official line export. This
mode validates image bytes, transcriptions, document identifiers, licence and
partition membership against the archive. It does not invent patient/date/total
labels or physician identities for correspondence text. The medical-data
review and leakage guards remain in place for the normal training mode.

The official archive was downloaded and its published checksum and ZIP CRCs
verified on 7 December 2026. `export_rimes.py ARCHIVE NEW_PRIVATE_DIRECTORY
--limit 8` prepares a bounded sample from each official partition without
extracting arbitrary archive paths. Its manifest is a **public line benchmark**,
not a medical-field training manifest; it does not invent patient/date/total
labels or writer identities for correspondence text.

On eight sampled official validation lines, baseline TrOCR small produced one
literal exact match and character error rate 0.2350, both with original and
autocontrast inputs. Mean inference time was 0.87 and 0.82 seconds respectively,
excluding initialization. The public test subset has not been evaluated. These
small validation results do not estimate medical-document accuracy.

`score_report.py PRIVATE_REPORT` computes per-field/per-variant exact matches
and character error rate without printing names or document text. Character
errors use Unicode NFC and Levenshtein distance; exact match ignores case and
outer whitespace. No guessed digit substitutions are applied.

Source and attribution: E. Grosicki, H. El-Abed, R. Messina / Mitek Systems,
[ICDAR 2011 French Handwriting Recognition Competition — line snippets](https://zenodo.org/records/10805048).
IAM is another English handwriting source, but its official registration/access
requirements must be completed rather than bypassed using unverified mirrors.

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

## Larger pretrained candidate

`fetch_trocr_base.py NEW_PRIVATE_DIRECTORY` downloads Microsoft's Base safetensors
checkpoint with a pinned revision and publisher SHA256 verification. It uses
four concurrent range requests and keeps weights outside Git. Run the existing
benchmark with `--model PRIVATE_DIRECTORY --precision float32`. Explicit
`--precision float16` is available, but it was much slower on this laptop.

The Base comparison improved some manually cropped amounts but did not recover
full names or the date. No production OCR change was made. See the
[measured comparison and limits](pretrained-base-2026-12-07.md).

## Automatic region experiment

`detect_amount_regions.py` uses Paddle's recognized total labels and polygons
on complete photos. `recognize_amount_regions.py` evaluates the resulting line
and whitespace-separated value crops with Base. It preserves strict abstentions,
conflicts, and uncorroborated candidates requiring review. It does not change
the API or client app. See [the results and reproduction commands](automatic-amounts-2026-12-07.md).
