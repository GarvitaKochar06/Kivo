# First milestone

User approved Jade Reserve. Three visual concepts, Flutter mobile source, Flutter JS web preview, standalone browser demo and FastAPI demo endpoint implemented. Tested the evening flow in both browser previews, manual expense and amount masking in HTML. Six Python ledger and API tests and standalone Dart ledger checks passed.

Windows Application Control blocked dartaotruntime.exe during widget tests. Do not disable security controls. Flutter JS web build succeeded. Widget tests and static analysis remain unverified. Android SDK and Java were not found. At this milestone there was no APK, authentication, persistent storage, bank sync, ML training or cloud deployment.

Work is local. Use git log -1 --oneline for the current revision. See SETUP.md for commands.


## Local journal milestone

Use Flutter on port 3106 and select Open my journal. Sample day remains separate. Local journal supports manual income and expense timestamps, editing, confirmed removal, date navigation, carry forward, spending by category, per-date budgets and a passphrase lock. Web data stays in that browser origin's local storage. No API upload.

The Flutter JS build passed. A separate test origin verified creation, a ₹125.50 sample expense, reload, lock, unlock and recovery. Dart checks covered IST midnight, carry, edits, removal, budgets, encryption and wrong passphrase rejection. Six Python tests passed. Android storage code is untested. Earlier widget runner limitations still apply. No APK or bank integration.


## Repository

The public source repository is https://github.com/GarvitaKochar06/Spendex. Browser journal entries and passphrases are outside git. No hosted app or published APK is included.

## Recovery and analysis

Encrypted file export, empty-slot restore, passphrase changes, confirmed erasure, concurrent write checks, CSV preview, weekly totals, repeated merchants and a daily briefing are implemented. An isolated browser exported the synthetic coffee transaction. Dart recovered the downloaded file and matched the amount, merchant and category. Full browser file-picker restore was not verified because browser access became unavailable. No main journal or bank records were used.

The mobile app trains a small local merchant classifier from 80 labelled examples. ml/report.html documents a 40-name holdout and synthetic weekly estimates. The forecast is a rolling average. Large-spend flags are statistical rules. Neither is a trained forecasting or anomaly detection model. Manual overrides take precedence.

GitHub Actions ran widget tests successfully on Linux after local Windows controls blocked the widget runner. The first successful APK run was 51118308838. The subsequent run 51119259641 includes opt-in Android reminders and CSV import. No physical-device verification or bank integration yet.

## Android preview verified

GitHub Actions run 51119259641 passed the demo API, Dart, widget and Android compilation steps for b02db91. The Spendex-debug artifact matched its GitHub SHA-256 digest. ZIP integrity and the APK manifest, Flutter asset manifest and classes.dex were checked. Extracted APK SHA-256 is e488a91a109b7c1c4f982c666bfd1631007f31006f711c81ce239229b5ce93a5. Physical Android testing is still pending. See NEXT_STEPS.md.

## Banking preview

Implemented demo consent, incremental purchases, disconnect and reviewed Flutter CSV imports. Added a synthetic statement and narrow-screen regression tests. Physical device checks remain pending.

## Planning and ML

Added recorded monthly net, encrypted monthly goals, repeat purchase and recurring charge review, refunds, purchase planning, keyword queries, receipt drafts, bill splitting and on-device inference. Run 51145356608 built the OCR preview. Verified the 93-row synthetic CSV, repeated import, recurring charge candidates, forecast and anomaly with Dart. Device OCR and notifications need hardware validation.

## Android 1.1

Verified two encrypted synthetic journals with distinct test passphrases. Merged 92 missing rows and retained a conflicting local budget. Repeated merge added zero records. The 61-day example ships in the app.
