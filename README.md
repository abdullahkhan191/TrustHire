# TrustHire

A location-based marketplace that connects people who need work done with nearby
workers and professionals. Final Year Project, BS Software Engineering, COMSATS
University Islamabad.

## Folders

```
app/                     Flutter app (Android first, also builds for web)
  lib/                   Source: models, app (controllers), features, services, core, widgets
  test/                  Widget and unit tests
  assets/                Demo data, fonts, images, audio, the trade classifier
  tool/                  Scripts that generate assets and check the tests
backend/
  database/              PostgreSQL schema: migrations/, test/, tool/
  ai-worker/             Cloudflare Worker between the app and the AI model
  stripe/                Creates Stripe test-mode payment links
ml/
  trade_classifier/      Trained model: job text to trade or off-topic (see its README);
                         the app runs it from app/assets/ml/
docs/
  product/               Overview, demo script, list of claims the app makes
  design/                Design system and brand guidelines
  archive/               Earlier plans and notes, kept for reference only
scripts/                 setup.ps1 and check.ps1
.github/workflows/       Checks on every push; web deploy (run by hand)
```

## Requirements

| Tool | Version | Needed for |
|---|---|---|
| Flutter (stable) | 3.50.3 | the app |
| Node.js | 20 or newer | the AI worker |
| Python | 3.10 or newer | the Stripe tool and the trade classifier |
| Android SDK | not set up yet | running on a phone or emulator |
| PostgreSQL | 16, not set up yet | the database tests |

Chrome is enough to run the app as a web page.

## Commands

Run these from the repository root, in PowerShell.

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File scripts\check.ps1
```

`setup.ps1` downloads the packages. `check.ps1` analyses the app and runs the
app, AI worker and Stripe tests.

To run the app in Chrome:

```powershell
cd app; flutter run -d chrome
```

The database tests need `psql` and a bash shell:
`backend/database/tool/verify_schema.sh`.

## State of the project

- The app keeps its data on the device. There is no server yet: the database
  schema exists but nothing connects to it.
- Sign-in is not built. Demo accounts stand in.
- Payments are simulated, except Stripe payment links in the web build.
- The app follows an earlier, smaller plan
  (`docs/archive/phase-1-system-logic.md`) than the current FYP report, so
  several features differ or are missing.
- Some addresses still point to accounts used earlier: the Stripe payment links
  (`app/lib/features/wallet/stripe_links.dart`), the allowed web origin
  (`backend/ai-worker/wrangler.toml`) and the AI worker URL
  (`.github/workflows/deploy-pages.yml`). Replace them with your own before
  deploying.

## Rules for changes

- Work on a branch and merge into `main`.
- Run `scripts\check.ps1` before committing.
- Never commit keys or `.env` files. `backend/stripe/.env.example` shows the
  names that are needed.
- Note notable changes in `CHANGELOG.md`.
- The app version is in `app/pubspec.yaml` and `app/lib/core/app_version.dart`;
  the two must match.
- Test names carry the test case ID from the report (for example `ATC-01`).
  `app/test/report_rules_test.dart` holds `ATC-01` to `ATC-19`; `ATC-20` to
  `ATC-44` are in the names of tests in the other files. Run only these with
  `flutter test --name "ATC-"`.
