# Pretrained TrOCR Base comparison — 7 December 2026

## Setup

Candidate: `microsoft/trocr-base-handwritten`, revision
`eaacaf452b06415df8f10bb6fad3a4c11e609406`.
Publisher safetensors SHA256:
`25a40cddc7e6120140a3d5b9e3dd3878a92ada7b4f312953ab22edc19c2a5acc`.
The 1,333,384,464-byte checkpoint was downloaded in checked byte ranges, assembled
and verified against that hash before inference. Model and medical data remain
outside Git. No training or cloud inference was used for this comparison.

Eight manually cropped fields had verified references: three patient-name crops,
one date crop and four total crops. These come from three source documents;
repeated photos/versions are not independent documents. Unverified name-line
transcriptions from other samples were excluded. All these medical examples
have been inspected before; this is an exploratory regression comparison, not
a fresh prospective test set.

TrOCR Small and Base were run on the exact same crops, at float32, with original
and autocontrast variants, four CPU threads, beam count three and a 64-token
generation cap. The laptop has 8 GB RAM. Initialization/download time is excluded
from reported inference timing. There is no automatic field localization in
this test, and these numbers are not whole-document app accuracy.

## Results

| Field-value matches | Small, original | Base, original | Small, contrast | Base, contrast |
| --- | --- | --- | --- | --- |
| Patient name | 0/3 | 0/3 | 0/3 | 0/3 |
| Date | 0/1 | 0/1 | 0/1 | 0/1 |
| Total | 1/4 | 2/4 | 0/4 | 2/4 |

For amounts, field matching permits numeric formatting equivalence, including
the Rs/MUR prefix and thousands separators; it does not infer currencies or
repair letters into digits. Date matching accepts equivalent valid calendar-date
formats. Name matching changes only Unicode normalization, case and whitespace;
it does not reorder words or replace a prediction with a known patient identity.
These rules were defined before inspecting Base's predictions.

Base's literal total-line exact matches were 1/4 in each variant. Its amount
field score was higher because one otherwise correct numeric value differed
in currency-prefix spacing. A different output contained trailing punctuation
and was deliberately not counted as a valid amount under the predefined rules.

Base's name character error rate was 0.7333 in each variant, versus Small's
2.8889 original and 1.1111 contrast. CER can exceed one when a model inserts
unrelated text; it must not be interpreted as `1 - accuracy`. Despite fewer
character errors, no full patient name matched.

Base float32 mean latency was 3.60 seconds/name, 3.64 seconds/date and 2.18
seconds/total for original inputs. Its full 16-prediction run took 44.05 seconds
of timed inference. Corresponding Small means were 0.80, 0.33 and 0.31 seconds.
These are observations on this laptop, not universal latency guarantees.

## Precision check

Base initially ran at float16 to reduce memory pressure. Its mean inference
times were roughly 19–29 seconds per crop. A float32 subset check was followed
by the complete float32 comparison. All 16 transcriptions were identical across
the two precisions in this experiment, while float32 was substantially faster.
Do not assume half precision improves CPU performance on this machine.

## Decision

Do not replace ClaimLens's OCR with Base. It improved some amount crops but
failed the names/date and is slower than Small. It may be worth investigating
as an amount-reading fallback after automatic region localization is evaluated,
but no fallback or new model has been enabled in the API. The app's existing
PaddleOCR, embedded PDF extraction and human-review workflow are unchanged.

Source: [Microsoft TrOCR Base handwritten model card](https://huggingface.co/microsoft/trocr-base-handwritten).
