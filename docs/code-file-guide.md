# ClaimLens file guide

Updated 20 December 2026. This guide describes the files tracked in this repository, including this guide. It excludes ignored local environments, Flutter and Android build output, downloaded models, private credentials, uploaded documents, and Git internals. These local files are not part of the source-file count.

**Total: 188 project files.** A source file can contain several classes or tasks; a file count is not a feature count.

## Counts by purpose

| Group | Files |
| --- | ---: |
| Backend code | 25 |
| Backend tests and fixtures | 21 |
| Build, service, and repository settings | 35 |
| Documentation | 27 |
| Flutter app code | 39 |
| Flutter tests | 14 |
| Handwriting experiment code | 11 |
| Handwriting experiment documentation and dependencies | 6 |
| Handwriting experiment tests | 4 |
| Launcher images | 5 |
| Project tools | 1 |

## How the app fits together

The phone starts in `mobile/claimlens_mobile/lib/main.dart`. Screens show the forms and lists. Providers hold shared account and claim state. Services send requests to the FastAPI backend. The backend checks the account, permissions, and claim stage before reading or changing Firebase data. Documents are stored privately by the backend. PaddleOCR and text readers return suggestions for review; they do not approve insurance claims. The separate handwriting experiments are not used by the running app.

For a first reading, follow `main.dart` -> `auth_provider.dart` -> `api_client.dart` -> `routers/auth.py` -> `security.py` -> `routers/claims.py` -> `processing.py` -> `extraction.py` -> `workflow.py`. Then open the screen for the feature you want to understand.

Comments explain file purpose, named tasks, and important workflow steps in simple English. They do not promise that an OCR reading is correct or that a prepared hosting configuration is deployed.

## Every file and what it contains

### Backend code

| File | What it contains |
| --- | --- |
| [services/api/app/__init__.py](../services/api/app/__init__.py) | Marks this folder as the API's Python package. |
| [services/api/app/backups.py](../services/api/app/backups.py) | Creates encrypted backups and provides commands to inspect or restore saved data. |
| [services/api/app/config.py](../services/api/app/config.py) | Loads server settings from the environment and checks maintenance and allowed website settings. |
| [services/api/app/documents.py](../services/api/app/documents.py) | Stores encrypted documents locally and checks permission or a signed link before download. |
| [services/api/app/extraction.py](../services/api/app/extraction.py) | Finds document types, patient and provider names, dates, currencies, and amounts in extracted text. |
| [services/api/app/firebase.py](../services/api/app/firebase.py) | Connects to Firebase and reads or updates Firestore records with claim access checks. |
| [services/api/app/hardening.py](../services/api/app/hardening.py) | Limits repeated requests and adds security headers and maintenance checks. |
| [services/api/app/jobs.py](../services/api/app/jobs.py) | Saves OCR jobs in Firestore and retries interrupted work using temporary worker leases. |
| [services/api/app/main.py](../services/api/app/main.py) | Creates the FastAPI app, connects routes, starts workers, and exposes health checks. |
| [services/api/app/ocr.py](../services/api/app/ocr.py) | Loads the PaddleOCR models and reads text from correctly oriented document images. |
| [services/api/app/permissions.py](../services/api/app/permissions.py) | Defines role permissions and checks whether a user has a required right. |
| [services/api/app/processing.py](../services/api/app/processing.py) | Reads PDFs, Word files, and images, then saves OCR fields and document processing results. |
| [services/api/app/provision_staff.py](../services/api/app/provision_staff.py) | Provides a command to create or assign the initial staff accounts and their roles. |
| [services/api/app/push.py](../services/api/app/push.py) | Registers device tokens and sends pending notification messages through Firebase. |
| [services/api/app/routers/__init__.py](../services/api/app/routers/__init__.py) | Marks the folder containing API endpoint groups as a Python package. |
| [services/api/app/routers/auth.py](../services/api/app/routers/auth.py) | Handles client sign-up, sign-in, token refresh, sign-out, and account emails through Firebase. |
| [services/api/app/routers/chat.py](../services/api/app/routers/chat.py) | Handles support conversations, messages, read markers, and access checks. |
| [services/api/app/routers/claim_tools.py](../services/api/app/routers/claim_tools.py) | Handles draft details, business settings, source previews, receipts, and appeals. |
| [services/api/app/routers/claims.py](../services/api/app/routers/claims.py) | Handles claim lists, dashboard totals, document uploads, processing requests, and confirmation. |
| [services/api/app/routers/profile.py](../services/api/app/routers/profile.py) | Handles the current user's profile, app unlock, and password changes. |
| [services/api/app/routers/workspace.py](../services/api/app/routers/workspace.py) | Handles staff claim actions, information requests, notifications, reports, and administrator account tasks. |
| [services/api/app/schemas.py](../services/api/app/schemas.py) | Defines the fields and validation rules accepted or returned by the API. |
| [services/api/app/security.py](../services/api/app/security.py) | Verifies Firebase tokens and checks the signed-in account before protected requests. |
| [services/api/app/serve.py](../services/api/app/serve.py) | Loads OCR before starting the API server so uploads can be processed when it is ready. |
| [services/api/app/workflow.py](../services/api/app/workflow.py) | Enforces claim stages, role rights, staff corrections, decisions, payments, and audit records. |

### Backend tests and fixtures

| File | What it contains |
| --- | --- |
| [services/api/tests/conftest.py](../services/api/tests/conftest.py) | Supplies shared test setup and fixtures for the API tests. |
| [services/api/tests/test_auth_guard.py](../services/api/tests/test_auth_guard.py) | Checks that protected requests reject missing or invalid sessions and inactive accounts. |
| [services/api/tests/test_chat.py](../services/api/tests/test_chat.py) | Checks chat input validation and role and conversation access rules without live accounts. |
| [services/api/tests/test_chat_live.py](../services/api/tests/test_chat_live.py) | Exercises real client and staff conversations against configured Firebase test data. |
| [services/api/tests/test_cloud_startup.py](../services/api/tests/test_cloud_startup.py) | Checks startup configuration, OCR preparation, and container-related settings. |
| [services/api/tests/test_extraction.py](../services/api/tests/test_extraction.py) | Checks document classification and extraction of names, dates, currencies, and amounts. |
| [services/api/tests/test_firebase_auth.py](../services/api/tests/test_firebase_auth.py) | Checks Firebase sign-in errors, refresh responses, and account status handling. |
| [services/api/tests/test_firebase_live.py](../services/api/tests/test_firebase_live.py) | Exercises Firebase account and claim operations with configured integration credentials. |
| [services/api/tests/test_health.py](../services/api/tests/test_health.py) | Checks the service identity and API health response. |
| [services/api/tests/test_internet_live.py](../services/api/tests/test_internet_live.py) | Checks the configured reachable API endpoint using integration test settings. |
| [services/api/tests/test_interrupted_upload_live.py](../services/api/tests/test_interrupted_upload_live.py) | Exercises interrupted upload and retry behaviour with configured integration data. |
| [services/api/tests/test_job_recovery.py](../services/api/tests/test_job_recovery.py) | Checks queued job states and recovery rules after interrupted OCR work. |
| [services/api/tests/test_local_documents.py](../services/api/tests/test_local_documents.py) | Checks private document storage, encryption, signed links, and backup behaviour. |
| [services/api/tests/test_multi_expense_live.py](../services/api/tests/test_multi_expense_live.py) | Exercises multiple expense documents and totals using configured Firebase integration data. |
| [services/api/tests/test_paddle_integration.py](../services/api/tests/test_paddle_integration.py) | Runs the configured PaddleOCR integration checks using the actual OCR environment. |
| [services/api/tests/test_paddle_ocr.py](../services/api/tests/test_paddle_ocr.py) | Checks image orientation and PaddleOCR response handling with controlled inputs. |
| [services/api/tests/test_queue_live.py](../services/api/tests/test_queue_live.py) | Exercises saved OCR queue behaviour against configured Firebase integration data. |
| [services/api/tests/test_readiness.py](../services/api/tests/test_readiness.py) | Checks account safeguards, workflow permissions, receipts, settings, and payment rules. |
| [services/api/tests/test_upload_completion.py](../services/api/tests/test_upload_completion.py) | Checks grouped upload saving, document ownership, claim state, matching audit IDs, and rollback after a saving failure. |
| [services/api/tests/test_workflow.py](../services/api/tests/test_workflow.py) | Checks permitted claim transitions, review corrections, amounts, and decision rules. |
| [services/api/tests/test_workspace_accounts_live.py](../services/api/tests/test_workspace_accounts_live.py) | Exercises administrator account tasks and staff permissions with integration test accounts. |

### Build, service, and repository settings

| File | What it contains |
| --- | --- |
| [.firebaserc](../.firebaserc) | Points the Firebase command-line tools to the existing claimelens project ID. |
| [.github/workflows/check.yml](../.github/workflows/check.yml) | Defines the automated repository checks run by GitHub Actions. |
| [.gitignore](../.gitignore) | Keeps private settings, local data, build output, and other excluded files out of Git. |
| [deploy/render.yaml](../deploy/render.yaml) | Describes a proposed Render deployment; it does not mean the service is deployed. |
| [firebase.json](../firebase.json) | Tells Firebase tooling where to find the Firestore rules. |
| [firebase/firestore.rules](../firebase/firestore.rules) | Blocks direct mobile database access; checked backend operations use Firebase Admin. |
| [mobile/claimlens_mobile/.gitignore](../mobile/claimlens_mobile/.gitignore) | Excludes generated Flutter files and local build output from Git. |
| [mobile/claimlens_mobile/.metadata](../mobile/claimlens_mobile/.metadata) | Records Flutter project metadata used by Flutter tooling. |
| [mobile/claimlens_mobile/analysis_options.yaml](../mobile/claimlens_mobile/analysis_options.yaml) | Configures the Dart analyzer and code style checks. |
| [mobile/claimlens_mobile/android/.gitignore](../mobile/claimlens_mobile/android/.gitignore) | Excludes machine-specific Android settings and generated build files. |
| [mobile/claimlens_mobile/android/app/build.gradle.kts](../mobile/claimlens_mobile/android/app/build.gradle.kts) | Sets Android identity, SDK versions, Java compatibility, app version, and release signing. |
| [mobile/claimlens_mobile/android/app/google-services.json](../mobile/claimlens_mobile/android/app/google-services.json) | Contains Firebase Android client configuration; it is not a server administrator credential. |
| [mobile/claimlens_mobile/android/app/src/debug/AndroidManifest.xml](../mobile/claimlens_mobile/android/app/src/debug/AndroidManifest.xml) | Adds permissions needed by the Android debug build. |
| [mobile/claimlens_mobile/android/app/src/main/AndroidManifest.xml](../mobile/claimlens_mobile/android/app/src/main/AndroidManifest.xml) | Declares the app name, activity, network and notification settings, and Android permissions. |
| [mobile/claimlens_mobile/android/app/src/main/kotlin/ai/claimlens/claimlens_mobile/MainActivity.kt](../mobile/claimlens_mobile/android/app/src/main/kotlin/ai/claimlens/claimlens_mobile/MainActivity.kt) | Opens Flutter through the Android activity required for device authentication. |
| [mobile/claimlens_mobile/android/app/src/main/res/drawable-v21/launch_background.xml](../mobile/claimlens_mobile/android/app/src/main/res/drawable-v21/launch_background.xml) | Sets the Android launch background for devices using this resource variant. |
| [mobile/claimlens_mobile/android/app/src/main/res/drawable/ic_claimlens.xml](../mobile/claimlens_mobile/android/app/src/main/res/drawable/ic_claimlens.xml) | Defines the Android vector version of the ClaimLens icon. |
| [mobile/claimlens_mobile/android/app/src/main/res/drawable/ic_stat_claimlens.xml](../mobile/claimlens_mobile/android/app/src/main/res/drawable/ic_stat_claimlens.xml) | Defines the small monochrome icon used for Android notifications. |
| [mobile/claimlens_mobile/android/app/src/main/res/drawable/launch_background.xml](../mobile/claimlens_mobile/android/app/src/main/res/drawable/launch_background.xml) | Sets the default Android launch background before Flutter draws its first frame. |
| [mobile/claimlens_mobile/android/app/src/main/res/values-night/styles.xml](../mobile/claimlens_mobile/android/app/src/main/res/values-night/styles.xml) | Sets Android launch and window styles for dark appearance. |
| [mobile/claimlens_mobile/android/app/src/main/res/values/styles.xml](../mobile/claimlens_mobile/android/app/src/main/res/values/styles.xml) | Sets default Android launch and window styles. |
| [mobile/claimlens_mobile/android/app/src/profile/AndroidManifest.xml](../mobile/claimlens_mobile/android/app/src/profile/AndroidManifest.xml) | Adds permissions needed by the Android performance profiling build. |
| [mobile/claimlens_mobile/android/build.gradle.kts](../mobile/claimlens_mobile/android/build.gradle.kts) | Configures shared Android build repositories and build folders. |
| [mobile/claimlens_mobile/android/gradle.properties](../mobile/claimlens_mobile/android/gradle.properties) | Sets Gradle memory and Android build options. |
| [mobile/claimlens_mobile/android/gradle/wrapper/gradle-wrapper.properties](../mobile/claimlens_mobile/android/gradle/wrapper/gradle-wrapper.properties) | Selects the Gradle distribution used for the Android build. |
| [mobile/claimlens_mobile/android/settings.gradle.kts](../mobile/claimlens_mobile/android/settings.gradle.kts) | Loads Flutter's Gradle integration and declares Android build plugin versions. |
| [mobile/claimlens_mobile/pubspec.lock](../mobile/claimlens_mobile/pubspec.lock) | Records the exact resolved Dart package versions for repeatable installs. |
| [mobile/claimlens_mobile/pubspec.yaml](../mobile/claimlens_mobile/pubspec.yaml) | Declares the Dart package, Flutter dependencies, assets, and app version. |
| [services/api/.dockerignore](../services/api/.dockerignore) | Keeps local secrets, environments, test files, and unwanted output out of the container build context. |
| [services/api/.env.example](../services/api/.env.example) | Shows the server setting names and example values without supplying private credentials. |
| [services/api/Dockerfile](../services/api/Dockerfile) | Describes the Python container environment and API startup command. |
| [services/api/requirements-dev.txt](../services/api/requirements-dev.txt) | Lists additional packages used to run API development checks and tests. |
| [services/api/requirements.txt](../services/api/requirements.txt) | Lists the live API packages, including FastAPI, Firebase Admin, document readers, and PaddleOCR. |
| [services/api/start-internet.ps1](../services/api/start-internet.ps1) | Starts a temporary development HTTPS tunnel and writes its build address; the computer must stay on. |
| [services/api/start-lan.ps1](../services/api/start-lan.ps1) | Starts the API on a chosen local IPv4 address and writes the matching mobile build setting. |

### Documentation

| File | What it contains |
| --- | --- |
| [README.md](../README.md) | Introduces ClaimLens and explains its roles, stack, setup, and main documentation. |
| [docs/chat-workflow-qa-2026-11-24.md](../docs/chat-workflow-qa-2026-11-24.md) | Records the chat and workflow checks performed for that dated build. |
| [docs/code-file-guide.md](../docs/code-file-guide.md) | Lists the project files, counts them by purpose, and explains where to start reading. |
| [docs/dissertation/ClaimLens_API_Schema.json](../docs/dissertation/ClaimLens_API_Schema.json) | Contains a saved API endpoint and data model schema for the portfolio reference. |
| [docs/dissertation/ClaimLens_Automatic_Amounts_2026-12-07.md](../docs/dissertation/ClaimLens_Automatic_Amounts_2026-12-07.md) | Copies the dated automatic amount experiment report into the portfolio bundle. |
| [docs/dissertation/ClaimLens_Chat_Workflow_QA.md](../docs/dissertation/ClaimLens_Chat_Workflow_QA.md) | Copies the dated chat and workflow verification report into the portfolio bundle. |
| [docs/dissertation/ClaimLens_OCR_Review_2026-12-07.md](../docs/dissertation/ClaimLens_OCR_Review_2026-12-07.md) | Explains the source comparison UI and the OCR review changes recorded on that date. |
| [docs/dissertation/ClaimLens_Pretrained_Handwriting_2026-12-07.md](../docs/dissertation/ClaimLens_Pretrained_Handwriting_2026-12-07.md) | Copies the dated pretrained handwriting model comparison into the portfolio bundle. |
| [docs/dissertation/ClaimLens_Project_Portfolio.docx](../docs/dissertation/ClaimLens_Project_Portfolio.docx) | Provides the Word version of the detailed dissertation project handbook. |
| [docs/dissertation/ClaimLens_Project_Portfolio.md](../docs/dissertation/ClaimLens_Project_Portfolio.md) | Provides the editable detailed dissertation handbook and generated API and source appendices. |
| [docs/dissertation/ClaimLens_Public_Handwriting_Pilot_2026-12-07.md](../docs/dissertation/ClaimLens_Public_Handwriting_Pilot_2026-12-07.md) | Copies the dated public handwriting training report into the portfolio bundle. |
| [docs/dissertation/ClaimLens_QA_Report.md](../docs/dissertation/ClaimLens_QA_Report.md) | Copies the dated general QA report into the portfolio bundle. |
| [docs/dissertation/ClaimLens_Source_Index.json](../docs/dissertation/ClaimLens_Source_Index.json) | Lists the indexed source paths, line counts, symbols, and content hashes for the saved source reference. |
| [docs/dissertation/ClaimLens_Source_Reference.md](../docs/dissertation/ClaimLens_Source_Reference.md) | Contains a numbered source snapshot for explaining the implementation in the dissertation. |
| [docs/dissertation/ClaimLens_Support_Chat_Guide.md](../docs/dissertation/ClaimLens_Support_Chat_Guide.md) | Copies the support chat feature guide into the portfolio bundle. |
| [docs/dissertation/README.md](../docs/dissertation/README.md) | Explains the portfolio files and the dates and limits of their verification evidence. |
| [docs/dissertation/verification-results.json](../docs/dissertation/verification-results.json) | Preserves the historical automated verification snapshot; it is not a new test run. |
| [docs/hotspot-demo.md](../docs/hotspot-demo.md) | Explains running a phone demo with the computer API over Wi-Fi or a hotspot. |
| [docs/mobile-architecture.md](../docs/mobile-architecture.md) | Describes the Flutter, FastAPI, Firebase, OCR, and document storage components. |
| [docs/mobile-workflows.md](../docs/mobile-workflows.md) | Describes the client and staff claim stages and account responsibilities. |
| [docs/ocr-review-workflow.md](../docs/ocr-review-workflow.md) | Explains source comparison, OCR corrections, amount reporting, and staff review. |
| [docs/qa-2026-11-24.md](../docs/qa-2026-11-24.md) | Records that date's test results, device checks, and known limitations. |
| [docs/release-readiness.md](../docs/release-readiness.md) | Tracks release preparation and remaining deployment and verification tasks. |
| [docs/render-deployment.md](../docs/render-deployment.md) | Explains the proposed hosting and storage migration and what still needs setup. |
| [docs/support-chat.md](../docs/support-chat.md) | Explains support conversations, staff access, message history, and unread counts. |
| [mobile/claimlens_mobile/README.md](../mobile/claimlens_mobile/README.md) | Explains mobile setup, dependencies, and how to build and run the Android app. |
| [services/api/README.md](../services/api/README.md) | Explains API dependencies, Firebase setup, local storage, and development commands. |

### Flutter app code

| File | What it contains |
| --- | --- |
| [mobile/claimlens_mobile/lib/app_theme.dart](../mobile/claimlens_mobile/lib/app_theme.dart) | Sets the shared colours, text styles, and light and dark themes. |
| [mobile/claimlens_mobile/lib/config/api_config.dart](../mobile/claimlens_mobile/lib/config/api_config.dart) | Reads the API server address supplied when the app is built. |
| [mobile/claimlens_mobile/lib/main.dart](../mobile/claimlens_mobile/lib/main.dart) | Starts Flutter, connects shared services, and chooses the sign-in or home screen. |
| [mobile/claimlens_mobile/lib/models/claim.dart](../mobile/claimlens_mobile/lib/models/claim.dart) | Defines claims, documents, OCR readings, totals, and the values sent for review. |
| [mobile/claimlens_mobile/lib/models/selected_document.dart](../mobile/claimlens_mobile/lib/models/selected_document.dart) | Holds a selected file's name, type, bytes, and size before upload. |
| [mobile/claimlens_mobile/lib/models/user_profile.dart](../mobile/claimlens_mobile/lib/models/user_profile.dart) | Reads the user's identity, role, account status, permissions, and preferences. |
| [mobile/claimlens_mobile/lib/providers/auth_provider.dart](../mobile/claimlens_mobile/lib/providers/auth_provider.dart) | Keeps track of sign-in, the current user, the app lock, and account changes. |
| [mobile/claimlens_mobile/lib/providers/claims_provider.dart](../mobile/claimlens_mobile/lib/providers/claims_provider.dart) | Loads dashboard totals and claim lists, including loading and error states. |
| [mobile/claimlens_mobile/lib/screens/app_shell.dart](../mobile/claimlens_mobile/lib/screens/app_shell.dart) | Holds the main navigation tabs and refreshes the unread chat count. |
| [mobile/claimlens_mobile/lib/screens/chat_screen.dart](../mobile/claimlens_mobile/lib/screens/chat_screen.dart) | Shows the conversation inbox and messages, and lets users send and read replies. |
| [mobile/claimlens_mobile/lib/screens/claim_details_screen.dart](../mobile/claimlens_mobile/lib/screens/claim_details_screen.dart) | Shows a claim's documents, progress, history, and actions allowed for this user. |
| [mobile/claimlens_mobile/lib/screens/claim_review_screen.dart](../mobile/claimlens_mobile/lib/screens/claim_review_screen.dart) | Shows the final names, included documents, and total before submitting a claim. |
| [mobile/claimlens_mobile/lib/screens/dashboard_screen.dart](../mobile/claimlens_mobile/lib/screens/dashboard_screen.dart) | Shows claim totals and shortcuts suited to the signed-in user's role. |
| [mobile/claimlens_mobile/lib/screens/document_preview_screen.dart](../mobile/claimlens_mobile/lib/screens/document_preview_screen.dart) | Downloads an allowed document and shows its image, PDF, or supported preview. |
| [mobile/claimlens_mobile/lib/screens/extracted_info_screen.dart](../mobile/claimlens_mobile/lib/screens/extracted_info_screen.dart) | Lets the client compare OCR readings with each source and report or correct mistakes. |
| [mobile/claimlens_mobile/lib/screens/help_screen.dart](../mobile/claimlens_mobile/lib/screens/help_screen.dart) | Shows the configured claim requirements, privacy notice, and support information. |
| [mobile/claimlens_mobile/lib/screens/history_screen.dart](../mobile/claimlens_mobile/lib/screens/history_screen.dart) | Shows claims with search and status filters. |
| [mobile/claimlens_mobile/lib/screens/information_response_screen.dart](../mobile/claimlens_mobile/lib/screens/information_response_screen.dart) | Lets a client answer a staff request and attach more documents. |
| [mobile/claimlens_mobile/lib/screens/login_screen.dart](../mobile/claimlens_mobile/lib/screens/login_screen.dart) | Shows sign-in, password recovery, sign-up, and the development connection setting. |
| [mobile/claimlens_mobile/lib/screens/new_claim_screen.dart](../mobile/claimlens_mobile/lib/screens/new_claim_screen.dart) | Shows document-first claim entry with a source picker, collapsed extra details, and a fixed Continue action. |
| [mobile/claimlens_mobile/lib/screens/password_recovery_screen.dart](../mobile/claimlens_mobile/lib/screens/password_recovery_screen.dart) | Requests a password reset email for an existing account. |
| [mobile/claimlens_mobile/lib/screens/processing_screen.dart](../mobile/claimlens_mobile/lib/screens/processing_screen.dart) | Requests OCR processing and waits for the claim's processing result. |
| [mobile/claimlens_mobile/lib/screens/profile_screen.dart](../mobile/claimlens_mobile/lib/screens/profile_screen.dart) | Shows account details and forms for profile, password, and preference changes. |
| [mobile/claimlens_mobile/lib/screens/required_password_screen.dart](../mobile/claimlens_mobile/lib/screens/required_password_screen.dart) | Requires a replacement password when an account has a temporary password. |
| [mobile/claimlens_mobile/lib/screens/signup_screen.dart](../mobile/claimlens_mobile/lib/screens/signup_screen.dart) | Registers a new client account and explains the email confirmation step. |
| [mobile/claimlens_mobile/lib/screens/splash_screen.dart](../mobile/claimlens_mobile/lib/screens/splash_screen.dart) | Shows a loading screen while the saved session is checked. |
| [mobile/claimlens_mobile/lib/screens/staff_review_screen.dart](../mobile/claimlens_mobile/lib/screens/staff_review_screen.dart) | Lets staff check source files and save corrections to names, fields, and document amounts. |
| [mobile/claimlens_mobile/lib/screens/workspace_screens.dart](../mobile/claimlens_mobile/lib/screens/workspace_screens.dart) | Contains staff menus, notifications, analytics, audit history, and administrator user forms. |
| [mobile/claimlens_mobile/lib/services/api_client.dart](../mobile/claimlens_mobile/lib/services/api_client.dart) | Sends API requests, stores session tokens, refreshes expired tokens, and checks server addresses. |
| [mobile/claimlens_mobile/lib/services/auth_service.dart](../mobile/claimlens_mobile/lib/services/auth_service.dart) | Calls the sign-in, profile, and sign-out endpoints and saves the returned session. |
| [mobile/claimlens_mobile/lib/services/claim_service.dart](../mobile/claimlens_mobile/lib/services/claim_service.dart) | Calls the claim endpoints for lists, uploads, details, OCR processing, and confirmation. |
| [mobile/claimlens_mobile/lib/services/push_service.dart](../mobile/claimlens_mobile/lib/services/push_service.dart) | Registers this installation for push messages and opens claims from notifications. |
| [mobile/claimlens_mobile/lib/services/workspace_service.dart](../mobile/claimlens_mobile/lib/services/workspace_service.dart) | Shares the signed-in API client with workspace screens and formats readable labels. |
| [mobile/claimlens_mobile/lib/widgets/claim_card.dart](../mobile/claimlens_mobile/lib/widgets/claim_card.dart) | Shows a reusable claim summary card that opens the claim details. |
| [mobile/claimlens_mobile/lib/widgets/claimlens_logo.dart](../mobile/claimlens_mobile/lib/widgets/claimlens_logo.dart) | Draws the ClaimLens logo directly in Flutter. |
| [mobile/claimlens_mobile/lib/widgets/ocr_review_hint.dart](../mobile/claimlens_mobile/lib/widgets/ocr_review_hint.dart) | Turns an OCR score into a review hint without claiming measured accuracy. |
| [mobile/claimlens_mobile/lib/widgets/session_guard.dart](../mobile/claimlens_mobile/lib/widgets/session_guard.dart) | Locks inactive staff sessions and shows password or device unlock controls. |
| [mobile/claimlens_mobile/lib/widgets/status_chip.dart](../mobile/claimlens_mobile/lib/widgets/status_chip.dart) | Shows each claim status as a readable coloured label. |
| [mobile/claimlens_mobile/lib/widgets/workspace_form.dart](../mobile/claimlens_mobile/lib/widgets/workspace_form.dart) | Builds shared forms from field descriptions and returns the entered values. |

### Flutter tests

| File | What it contains |
| --- | --- |
| [mobile/claimlens_mobile/test/account_forms_test.dart](../mobile/claimlens_mobile/test/account_forms_test.dart) | Checks that account forms validate fields and send the expected account actions. |
| [mobile/claimlens_mobile/test/chat_test.dart](../mobile/claimlens_mobile/test/chat_test.dart) | Checks conversation access, inbox rendering, and message interactions in the mobile UI. |
| [mobile/claimlens_mobile/test/claim_model_test.dart](../mobile/claimlens_mobile/test/claim_model_test.dart) | Checks how API claim values are converted into Dart models. |
| [mobile/claimlens_mobile/test/dashboard_layout_test.dart](../mobile/claimlens_mobile/test/dashboard_layout_test.dart) | Checks dashboard cards and navigation at the tested screen sizes. |
| [mobile/claimlens_mobile/test/extraction_workflow_test.dart](../mobile/claimlens_mobile/test/extraction_workflow_test.dart) | Checks document review, missing values, and the claim confirmation flow. |
| [mobile/claimlens_mobile/test/logo_layout_test.dart](../mobile/claimlens_mobile/test/logo_layout_test.dart) | Checks that the ClaimLens logo fits its supported layouts. |
| [mobile/claimlens_mobile/test/network_recovery_test.dart](../mobile/claimlens_mobile/test/network_recovery_test.dart) | Checks saved sessions and recovery from temporary connection failures. |
| [mobile/claimlens_mobile/test/ocr_review_workflow_test.dart](../mobile/claimlens_mobile/test/ocr_review_workflow_test.dart) | Checks conflicting names, OCR review hints, source comparison, and required review values. |
| [mobile/claimlens_mobile/test/readiness_ui_test.dart](../mobile/claimlens_mobile/test/readiness_ui_test.dart) | Checks document previews, staff correction forms, and account unlock screens. |
| [mobile/claimlens_mobile/test/server_configuration_test.dart](../mobile/claimlens_mobile/test/server_configuration_test.dart) | Checks validation and saving of development API addresses. |
| [mobile/claimlens_mobile/test/signup_navigation_test.dart](../mobile/claimlens_mobile/test/signup_navigation_test.dart) | Checks navigation between sign-in and client registration. |
| [mobile/claimlens_mobile/test/staff_review_layout_test.dart](../mobile/claimlens_mobile/test/staff_review_layout_test.dart) | Checks staff review scrolling and validation of fields that move off screen. |
| [mobile/claimlens_mobile/test/upload_progress_test.dart](../mobile/claimlens_mobile/test/upload_progress_test.dart) | Checks compact claim entry, small-screen layouts, document choices, upload stages, extra details, and retries. |
| [mobile/claimlens_mobile/test/workspace_navigation_test.dart](../mobile/claimlens_mobile/test/workspace_navigation_test.dart) | Checks role-specific workspace navigation and the options shown for each account. |

### Handwriting experiment code

| File | What it contains |
| --- | --- |
| [experiments/handwriting/amount_regions.py](../experiments/handwriting/amount_regions.py) | Finds possible total lines and compares amount readings; this is an experiment, not the live OCR pipeline. |
| [experiments/handwriting/benchmark_lines.py](../experiments/handwriting/benchmark_lines.py) | Runs a handwriting model on labelled image crops and saves its readings and timing. |
| [experiments/handwriting/dataset.py](../experiments/handwriting/dataset.py) | Checks private handwriting labels and separates samples by writer for training and evaluation. |
| [experiments/handwriting/detect_amount_regions.py](../experiments/handwriting/detect_amount_regions.py) | Uses OCR word positions to locate possible total regions in sample photos. |
| [experiments/handwriting/export_rimes.py](../experiments/handwriting/export_rimes.py) | Prepares verified public RIMES line samples for a separate training experiment. |
| [experiments/handwriting/fetch_rimes.py](../experiments/handwriting/fetch_rimes.py) | Downloads the public RIMES archive and checks its expected file hash. |
| [experiments/handwriting/fetch_trocr_base.py](../experiments/handwriting/fetch_trocr_base.py) | Downloads the selected TrOCR model files and checks their expected hashes. |
| [experiments/handwriting/recognize_amount_regions.py](../experiments/handwriting/recognize_amount_regions.py) | Reads automatically located amount crops and records agreement or uncertainty. |
| [experiments/handwriting/rimes_training.py](../experiments/handwriting/rimes_training.py) | Checks that public handwriting samples keep the original text labels and dataset partitions. |
| [experiments/handwriting/score_report.py](../experiments/handwriting/score_report.py) | Compares model readings with confirmed labels and reports field matches and character errors. |
| [experiments/handwriting/train_lines.py](../experiments/handwriting/train_lines.py) | Trains an experimental handwriting model only after the dataset passes its checks. |

### Handwriting experiment documentation and dependencies

| File | What it contains |
| --- | --- |
| [experiments/handwriting/README.md](../experiments/handwriting/README.md) | Explains the handwriting experiment setup, dataset rules, and evaluation limits. |
| [experiments/handwriting/automatic-amounts-2026-12-07.md](../experiments/handwriting/automatic-amounts-2026-12-07.md) | Records the automatic amount crop experiment and its observed failures. |
| [experiments/handwriting/evaluation-2026-12-07.md](../experiments/handwriting/evaluation-2026-12-07.md) | Records the handwriting sample evaluation results and their limits. |
| [experiments/handwriting/pretrained-base-2026-12-07.md](../experiments/handwriting/pretrained-base-2026-12-07.md) | Records results from comparing the pretrained TrOCR models. |
| [experiments/handwriting/public-pilot-2026-12-07.md](../experiments/handwriting/public-pilot-2026-12-07.md) | Records the public handwriting training pilot and why it was not enabled in the app. |
| [experiments/handwriting/requirements.txt](../experiments/handwriting/requirements.txt) | Lists extra packages for isolated handwriting experiments, separate from the live API dependencies. |

### Handwriting experiment tests

| File | What it contains |
| --- | --- |
| [experiments/handwriting/test_amount_regions.py](../experiments/handwriting/test_amount_regions.py) | Checks total region geometry and prevents uncertain amount readings from becoming confirmed values. |
| [experiments/handwriting/test_dataset.py](../experiments/handwriting/test_dataset.py) | Checks label verification, writer separation, and refusal to train from an insufficient dataset. |
| [experiments/handwriting/test_metrics.py](../experiments/handwriting/test_metrics.py) | Checks character error calculations and supported amount and date comparison rules. |
| [experiments/handwriting/test_rimes_training.py](../experiments/handwriting/test_rimes_training.py) | Checks that public samples retain their original images, text labels, and train/test partitions. |

### Launcher images

| File | What it contains |
| --- | --- |
| [mobile/claimlens_mobile/android/app/src/main/res/mipmap-hdpi/ic_launcher.png](../mobile/claimlens_mobile/android/app/src/main/res/mipmap-hdpi/ic_launcher.png) | Contains the Android launcher icon image for hdpi screen density. |
| [mobile/claimlens_mobile/android/app/src/main/res/mipmap-mdpi/ic_launcher.png](../mobile/claimlens_mobile/android/app/src/main/res/mipmap-mdpi/ic_launcher.png) | Contains the Android launcher icon image for mdpi screen density. |
| [mobile/claimlens_mobile/android/app/src/main/res/mipmap-xhdpi/ic_launcher.png](../mobile/claimlens_mobile/android/app/src/main/res/mipmap-xhdpi/ic_launcher.png) | Contains the Android launcher icon image for xhdpi screen density. |
| [mobile/claimlens_mobile/android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png](../mobile/claimlens_mobile/android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png) | Contains the Android launcher icon image for xxhdpi screen density. |
| [mobile/claimlens_mobile/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png](../mobile/claimlens_mobile/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png) | Contains the Android launcher icon image for xxxhdpi screen density. |

### Project tools

| File | What it contains |
| --- | --- |
| [scripts/build_portfolio.py](../scripts/build_portfolio.py) | Builds the dissertation handbook, numbered source reference, API schema, and downloadable portfolio archive. |
