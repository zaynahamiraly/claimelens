# Local handwriting evaluation — 7 December 2026

## Scope

Four private photographs represent three source documents: a general-practice
document, two photos of the same dental document, and another prescription.
The user confirmed patient names for all four photos, the date of the first
document and the amounts visible on the first and dental documents.
The other dates remain unconfirmed and are excluded from accuracy claims.
Images, identifying transcriptions, crop coordinates and raw output remain
outside the repository. Duplicate photos are not independent documents.

## Findings

The existing English mobile PaddleOCR pipeline preserved the first document's
printed provider heading and handwritten total, but missed its patient name.
The larger PP-OCRv5 server detector/recognizer still failed to recover that
confirmed name and date. On the three additional photos, mobile inference took
1.8–2.4 seconds per full image; server inference took 46.3–59 seconds, excluding
model initialization. Neither pipeline reliably recovered the dental total.

Additional mobile-model trials used CLAHE contrast enhancement, a red-channel
image and four overlapping horizontal bands on each photograph. These variants
did not recover the confirmed patient names or dental totals reliably. Some
variants generated incorrect patient text rather than leaving the field empty.

Microsoft TrOCR small-handwritten was tested locally on manually selected
single-line regions, with original pixels and an autocontrast grayscale variant.
The downloaded model's SHA256 was checked against the publisher's file metadata.
Across the eight patient-name predictions (four photos, two variants), none
exactly matched the user-confirmed name. Neither first-document date prediction
matched its confirmed transcription. None of the six total predictions exactly
matched the expected numeric transcription. Some outputs were unrelated words.
These are literal-transcription results; no guessed character substitutions or
expected-answer replacements were used. Per-crop inference took roughly
0.2–0.8 seconds, excluding initialization.

## Interpretation and resulting changes

These small, manually selected tests do not measure population accuracy and do
not establish that a different handwriting model cannot help. They do show that
these specific candidates should not replace the current pipeline by default.
Manual crop tests also exclude the difficulty of locating fields automatically.

No new model, preprocessing variant or experimental dependency was added to the
production API. Existing validation fixes reject malformed dates, address labels
as patient names and address-column text as a provider when a clear doctor heading
exists. That reduces incorrect autofill; it does not repair handwriting recognition.

The next justified experiment is a larger, independently labelled collection
spanning different writers and document formats, followed by recognition-model
comparison or fine-tuning with a separate holdout set. Any candidate must preserve
the working printed/PDF pipeline, demonstrate field-level improvement and record
conflicting or unreadable values for human verification. No 100% accuracy claim
is supported by this evaluation.
