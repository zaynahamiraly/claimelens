# Automatic amount-region experiment — 7 December 2026

## Purpose and protocol

Test whether manually cropped amount improvements survive automatic localization.
Six previously inspected photographs represent four source documents. Four photos
have visible reference totals; two have no visible monetary total. Duplicate
photos and modified versions remain grouped by source document. No image or
identifying transcription is committed.

Stage one runs the existing mobile PaddleOCR on each complete EXIF-oriented photo.
The locator uses recognized total-label text and its polygons, joining detached
boxes on the same row and clipping padded regions to the image. Explicit lab/tax
labels are excluded. No reference amount, patient identity or manual coordinates
are used to locate a region. This is a narrow total-label prototype; exclusions
are not a comprehensive medical-document classifier.

Stage two runs pretrained TrOCR Base at float32 on the resulting line regions,
with original and autocontrast variants. The first whole-line experiment yielded
no strict numeric proposals. Extra label/currency misreads were not silently
deleted to manufacture a match.

A second exploratory version uses a horizontal whitespace gap to separate the
value area. Long ruling lines are ignored for gap detection and a minimum crop
width reduces the risk of retaining only a trailing digit. This method was
developed on these same photos; its results are not held-out accuracy evidence.

## Results

| Measure | Result |
| --- | --- |
| Positive photos with a detected total region | 3/4 |
| No-total photos with a selected region | 0/2 |
| Whole-line-only agreed correct proposals | 0/4 |
| Line plus value-region agreed correct proposals | 1/4 |
| Additional correct single-reading candidate, review only | 1/4 |
| Incorrect numeric proposals/candidates observed | 0 |
| Candidates on no-total photos | 0/2 |

The existing Paddle extraction also recovered 1/4 reference totals with no
amount on the two no-total photos. The strict secondary agreement did not improve
that baseline. One additional photo produced a correct but uncorroborated value.
The newest handwritten total was missed because its label was misrecognized.
The prototype abstains instead of treating medication quantities as amounts.

Numeric parsing does not repair letters into digits, infer currencies or reverse
minus signs. Matching original/contrast outputs are correlated views of the same
image, not independent confirmations or calibrated confidence. A single valid
reading is separately marked `single_numeric_reading`. Conflicting numeric
readings yield no proposal. Even agreement is marked `agreement_requires_review`.

Secondary inference across the three located regions and their original/value
crops took 43.26 seconds of timed inference, excluding model initialization and
Paddle localization. This is a small exploratory sample; the absence of false
proposals here does not establish safety or accuracy on other documents.

## Reproduction

Use the Paddle environment to run:

```text
python experiments/handwriting/detect_amount_regions.py PRIVATE_MANIFEST NEW_PRIVATE_REGION_DIRECTORY
```

Then use the isolated handwriting environment:

```text
python experiments/handwriting/recognize_amount_regions.py PRIVATE_REGION_DIRECTORY NEW_PRIVATE_REPORT --model PRIVATE_BASE_MODEL
```

Keep all output directories outside Git. Reports retain raw readings, crop
geometry, explicit abstentions and separate review-only candidates.

## Decision

Keep this experiment out of the default app. Region localization works on some
photos, but reliable amount recovery and names/dates remain unresolved. A future
UI may display uncertain readings with the source crop for explicit correction
and staff review; these outputs must not approve claims or change payable totals.
No API dependencies, model selection or mobile build were changed by this work.
