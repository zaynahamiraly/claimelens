# Reviewing uncertain OCR in ClaimLens

The review screen presents extracted values as suggestions. Numeric extraction
scores are not shown as probabilities of correctness. Missing readings prompt
manual entry; uncertain readings prompt comparison with the source. Even a
high-scored reading still needs checking. Previously corrected fields retain a
separate explanation.

## Client review

The **Compare source documents** panel lists each document's stored patient,
provider and date readings. Tapping a document opens its authenticated preview,
including page navigation and zoom where supported. These stored readings may
include corrections; the original source remains the reference.

When documents contain different nonempty patient-name readings, the screen
expands the comparison panel, flags the mismatch and leaves the patient name
blank. It no longer silently chooses the highest-scored name. The client must
enter the correct name before reaching the summary. Matching ignores case and
repeated whitespace, not spelling differences or word order. This does not
establish that different readings refer to the same person.

An unread currency is labelled **currency not read**, rather than displaying the
claim's selected currency as though OCR detected it. The selected currency still
needs checking against the source. A missing amount prompts entry only when a
payable total is visible; supporting documents can stay excluded.

The existing correction workflow is preserved: an extracted amount stays read
only until the client selects **Report incorrect amount**. The changed amount
remains a proposal for claims-officer verification. No experimental handwriting
model or automatic-region candidate has been enabled in this screen.

## Staff review and validation

Staff can open the authenticated document preview even when no public signed
URL is attached. The backend continues to enforce access permissions. Source
amounts, client proposals and reviewer-confirmed values remain distinct.

Client and staff required-value checks read controller contents directly as
well as validating visible form fields. This prevents a scrolled-off name field
from bypassing validation in a lazy list. Non-finite values such as NaN and
Infinity are rejected. Staff amounts, currencies and extracted fields are
checked before posting a correction. Existing server validation, role checks,
audit logging and staff decision/payment permissions are unchanged.

## Verification — 7 December 2026

- Full Flutter suite: **48 passed**.
- Flutter analyzer: **no issues**.
- Regression checks cover conflicting identities with different scores,
  private source preview without a signed URL, unknown-currency labels,
  non-finite client amounts, required names after scrolling, correction reporting,
  and layout at narrow widths/system navigation insets.

These are automated widget/model checks. The updated UI has not yet been
installed or checked on a physical phone. Handwriting recognition itself remains
unreliable; this change improves verification and correction rather than claiming
an OCR accuracy improvement. Prior live-device/hosting reports are historical
evidence and are not rerun by this update.
