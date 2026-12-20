# Mobile roles and workflows

The Flutter app is the active user interface. Firebase Authentication provides
accounts, Firestore stores application data, and FastAPI enforces authorization
and runs PaddleOCR. Uploaded documents stay in the configured private local folder;
Firebase Storage and billing are not required for this development setup.

## Claim lifecycle

1. A client taps **Add documents** and chooses the camera, photos, or files.
   The new claim screen shows selected files first and keeps **Continue** visible
   at the bottom. Member, policy, date, and notes fields are under **Additional
   details**. Help and **Save draft for later** are in the top bar.
   Maximum: ten PDF, JPEG, PNG, or DOCX documents per claim, 10 MB per document.
2. The API extracts document text. The client compares the source, confirms identity
   and payable document amounts, then submits the claim for review.
3. An officer takes an unassigned review claim, or a supervisor/administrator assigns
   it. Officers access their own assignments and unassigned review claims.
4. Reviewers compare source evidence, correct identity/fields/document totals, and
   verify the claim. Human corrections remain in the audit trail.
5. Reviewers can request more information, including questions, requested documents,
   an optional deadline and a private staff note. Clients see the request without
   its internal note and can reply with text and supporting files.
6. Additional files are extracted without overwriting previously reviewed document
   fields. The reviewer must reconfirm document totals before verification.
7. A supervisor/administrator approves or rejects a verified claim with decision
   notes. The approved amount cannot exceed the claimed amount.
8. An approved claim can move to payment pending, then paid. These actions record
   settlement status; they do not initiate a financial transfer.

Statuses: uploaded, processing, review required, information required, information
received, verified, approved, rejected, payment pending, paid, processing failed.
Draft extraction failures can be retried from the claim details screen.

See [OCR review and correction](ocr-review-workflow.md) for source comparison,
conflicting patient readings, unread currencies and validation after scrolling.

## Workspace tools

- Claims: search reference/patient/provider, filter every status, filter assignment,
  and use a separate review queue. Lists show up to 200 matching claims.
- Analytics: date range, status counts, monthly volumes and claimed/approved/paid
  totals grouped by currency. Officers see only their accessible claims.
- Audit: searchable claim/account events. Latest 200 matching events are displayed.
- Notifications: in-app updates for submissions, assignments, requests, verification,
  decisions and settlement. The app checks unread counts every 30 seconds while the
  workspace is open; remote OS push notifications are not configured.
- Account: name, phone, appearance, notification badge preference, password change
  with current-password verification, and sign out.
- User access (administrator): create accounts, edit roles/status, create private
  Firebase recovery links, and delete logins without deleting claim/audit history.
  Administrators cannot disable/demote/delete themselves or remove the last active
  administrator. Passwords and recovery tokens are excluded from audit records.

## Local development limits

For the current wired demo, run the API on `127.0.0.1:8000`, connect the authorized
Android phone, and run `adb reverse tcp:8000 tcp:8000`. Build the mobile app with
`--dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1`. This routes app traffic
through USB. Keep the cable connected for this build; a different Wi-Fi setup can
be tested separately. Changing the configured server address clears the saved
session once, so the client must sign in again after switching builds.

The local demo may set `REQUIRE_EMAIL_VERIFICATION=false` in the private API `.env`
file when using placeholder email addresses. This removes the submission gate and
hides the verification banner, including for existing accounts. It does not mark
an address as verified or change account roles. The server default and the example
configuration keep verification enabled; new demo signups do not send confirmation
emails while the local setting is disabled.

The phone can use Wi-Fi or mobile data through `services/api/start-internet.ps1`.
Build with its generated HTTPS endpoint; the cable is then unnecessary. The API
computer must remain awake and online. The temporary tunnel address changes when
the tunnel is recreated; a stable deployment is needed for independent use while
the computer is off. For USB development, run `adb reverse tcp:8000 tcp:8000` after
reconnecting the phone.
Notifications are in-app, and payment status is entered by staff. No paid service
has been enabled by these screens.

## Verification

The upload screen separates preparing files, sending bytes, and finishing the
upload. A percentage is shown only while bytes are passed to the connection; once
those bytes are buffered, an indeterminate indicator remains until the server replies.
Files and validated claim details now travel in one multipart request, removing
the extra information-saving request from the normal upload path. Invalid details
are rejected before records or files are created. Older clients may still use the
separate draft information endpoint.
The API writes document records, upload audit events, and the upload-complete flag
in one checked Firestore transaction. OCR runs as a separate step afterward.
The mobile upload has a 45-second overall confirmation deadline, including session
refresh and retry time. On expiry it cancels the network request and offers a clear
retry message instead of waiting indefinitely. A timeout is not success: the server
may already have saved the draft, so the screen keeps its request key to reuse that
draft safely on retry. Closing the upload screen also cancels the active request.
The upload regression tests cover a delayed server reply, resetting progress on
retry, document ownership, stale claim states, audit IDs, and cleanup after failure.
On 20 December 2026, the suites passed 55 Flutter tests and 147 API tests, with eight
API integration tests skipped. These checks do not measure live upload latency.

Separate controlled checks used generated 2.2 MB JPEGs and disposable accounts.
Backend uploads completed in roughly 1.6-2.6 seconds. An Android HTTP upload over
the existing Wi-Fi did not complete within the test limit. After combining files
and claim details, the same phone's USB test sent its bytes in about 0.14 seconds
and received a successful saved-draft response in about 2.3 seconds. This diagnoses
the tested wireless path; it is not
a guarantee for other file sizes or networks. Test drafts, files, and accounts were
removed, and no test claim was submitted for staff review.

`services/api/tests/test_workflow.py` checks role boundaries and state transitions.
The opt-in Firebase integration test creates disposable accounts and walks through
upload, extraction, confirmation, assignment, information response with evidence,
correction, verification, approval and settlement, checking privacy along the way.
It removes only its own records and does not email users.

Flutter tests cover signup/recovery, role-specific navigation, and dashboard layout
at 320–412 logical pixels with text scaling up to 200 percent. Tests should run from
a local build copy outside OneDrive if Windows locks generated test assets.

PaddlePaddle is pinned to 3.2.2 because Windows Smart App Control blocks the
`common.dll` shipped with 3.3.1 on the development computer. The compatible runtime
passes real image and scanned-PDF extraction without changing Windows security
policy. Model-host connectivity probing is skipped; missing official models still
download normally.
