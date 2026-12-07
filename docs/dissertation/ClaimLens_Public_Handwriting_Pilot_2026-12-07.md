# Public handwriting training pilot — 7 December 2026

## Protocol

Starting model: Microsoft TrOCR small-handwritten, downloaded locally and checked
against the publisher's SHA256. Public source: official RIMES 2011 line archive,
with its published checksum and ZIP CRCs verified. Licence: CC-BY-NC-4.0.

Selection was deterministic: SHA256 ordering of line identifiers within each
official partition. Training used 64 lines, validation 16 and a reserved public
test subset contained 16 lines. The first 16 validation/test entries of the
64-per-partition export were selected. Medical images were not used in this
training run. The official public test subset has not been decoded or used for
checkpoint selection.

Before loading the model, training checked every selected image and transcription
against the official archive and rejected changed labels, incorrect partitions,
modified images and overlapping source documents. Writer identities are not
asserted from document identifiers. The initial manifest preparation exposed an
incorrect Windows text decoding; verification rejected it before any training,
and the manifest was regenerated explicitly as UTF-8.

Training used CPU, batch size one, AdamW at 5e-6, gradient clipping at 1, seed 42
and two epochs. Checkpoint selection used lowest validation loss. Checkpoints
and raw reports are outside Git. Decoder start-token configuration was explicit.

## Results

| Measure | Original model | Fine-tuned candidate |
| --- | --- | --- |
| Original-input validation exact lines | 1/16 | 1/16 |
| Original-input character error rate | 0.3311 | 0.4845 |
| Autocontrast validation exact lines | 1/16 | 1/16 |
| Autocontrast character error rate | 0.3311 | 0.4845 |

Character error rate uses NFC-normalized Unicode and Levenshtein edits divided
by reference-character count. Exact matches ignore case and surrounding spaces.
Original and contrast variants are repeated evaluations of the same lines, not
independent samples. This 16-line validation set is too small to establish
population performance. Its scores are not medical-field accuracy.

Training loss fell from 8.5802 to 6.6800; validation loss fell from 7.0566 to
6.5639 between the two epochs. Recognition error nevertheless increased.
Loss improvement alone is therefore insufficient for promotion.

On the separately kept medical name/total crops from two photos of one
prescription, the candidate failed literal exact matches for both names and
the amount, in original and contrast variants. These clinical examples had
already been inspected during earlier experiments; they are a regression check,
not a fresh independent medical test set. The numeric crop previously read
correctly by baseline TrOCR was also wrong after this public-data fine-tuning.

## Decision

Reject this candidate. No app/API model or medical document data was changed,
and no experimental dependency was added to the API environment. This is a
bounded pilot, not full-corpus training. It demonstrates a regression for this
configuration, not that public handwriting training cannot help.

Any further candidate must be selected and compared using decoded recognition
metrics, preserve readable numbers, and pass printed/PDF and medical regression
checks before deployment. Larger-scale training or a different pretrained model
remains unvalidated. The current handwriting-recognition limitation is unresolved.

Source: [RIMES 2011 line dataset](https://zenodo.org/records/10805048).
