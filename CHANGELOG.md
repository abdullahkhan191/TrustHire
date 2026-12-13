# Changelog

## [Unreleased]

### Changed

- Test case IDs `ATC-20` to `ATC-44` added to the names of existing tests of the
  core rules, for the report's traceability matrix. No app behaviour changed.

### Added

- `ml/trade_classifier/`: a classifier trained on 1,339 sentences in English,
  Roman Urdu and Urdu that gives a job's trade, marks a question about the app,
  or refuses anything else. Dataset, training script and results included
  (test accuracy 0.75; 87% of off-topic questions refused on a separate
  challenge set).
- The trade classifier runs in the app, on the phone
  (`app/lib/services/ml/trade_classifier.dart`, model in `app/assets/ml/`):
  - The assistant refuses a question outside the app (FR-157) before searching
    or asking an AI model: "I can only help with TrustHire". It refuses only
    when the classifier says off-topic and the word list finds no trade, work,
    worker, "near me", voice note or own post, because the classifier reads
    short searches like "plumber chahiye" as off-topic.
  - The job form suggests the trade its title and message describe; tapping
    the suggestion adds it. It is never chosen for the user.
  - Tests ATC-45 to ATC-49, including one that checks the app gives the class
    scikit-learn gives for all 1,454 sentences.

## [0.39.1] - 2026-12-13

### Added

- An Android APK is built on GitHub (`.github/workflows/android.yml`).
- Gradle 9.5.0, Android Gradle Plugin 9.3.1 and Kotlin 2.4.20, as Flutter
  3.50.3 requires.

### Fixed

- On Android the app had no permission to read the location or use the
  microphone, and voice notes had nowhere to be recorded to.

## [0.39.0] - 2026-12-13

### Added

- Arrival PIN (FR-149 to FR-152, FR-199). Confirming arrival shows the hirer a
  four digit code; the job starts only when the worker enters it. The code lasts
  thirty minutes, three wrong tries lock entry for ten minutes, and the hirer
  can ask for a new one. Arrival is confirmed by hand: there is no 100 m check
  yet, and the code is stored on the device until there is a server.

## [0.38.0] - 2026-12-13

### Changed

- No phone numbers. The job form no longer asks for one, job details no longer
  show one, and chat is the way to reach the other person (BR-51).
- The worker submits finished work, with an optional note and photo, and the
  hirer finishes the job (BR-15 to BR-17). Adds the `submitted` status and
  database migration `0006_job_submission.sql`.
- Chat is read-only after a job is finished (BR-55).
- Workers see the hirer's rating, review count and finished jobs (FR-040).
- Ratings use the weighted reputation score, shown with the review count
  (BR-58).
- New repository layout: `app/`, `backend/`, `docs/`, `scripts/`.
- History started fresh at version 0.37.0.

### Fixed

- The commission for a finished job was taken from whoever tapped finish, the
  hirer. It now comes from the worker's tokens (FR-139).
- A direct booking lost its worker and listed price when the job list was read
  back, and turned into an ordinary open job.
- The chosen worker was told the job had been given to someone.
- Two tests that failed on Windows because they compared file paths with `/`.

### Added

- Test cases `ATC-01` to `ATC-13` in `app/test/report_rules_test.dart`.
