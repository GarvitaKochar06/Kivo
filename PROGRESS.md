# First milestone

User approved Jade Reserve. Three visual concepts, Flutter mobile source, Flutter JS web preview, standalone browser demo and FastAPI demo endpoint implemented. Tested the evening flow in both browser previews, manual expense and amount masking in HTML. Six Python ledger and API tests and standalone Dart ledger checks passed.

Windows Application Control blocked dartaotruntime.exe during widget tests. Do not disable security controls. Flutter JS web build succeeded. Widget tests and static analysis remain unverified. Android SDK and Java were not found. At this milestone there was no APK, authentication, persistent storage, bank sync, ML training or cloud deployment.

Work is local. Use git log -1 --oneline for the current revision. See SETUP.md for commands.


## Local journal milestone

Use Flutter on port 3106 and select Open my journal. Sample day remains separate. Local journal supports manual income and expense timestamps, editing, confirmed removal, date navigation, carry forward, spending by category, per-date budgets and a passphrase lock. Web data stays in that browser origin's local storage. No API upload.

The Flutter JS build passed. A separate test origin verified creation, a ₹125.50 sample expense, reload, lock, unlock and recovery. Dart checks covered IST midnight, carry, edits, removal, budgets, encryption and wrong passphrase rejection. Six Python tests passed. Android storage code is untested. Earlier widget runner limitations still apply. No APK or bank integration.


## Repository

The public source repository is https://github.com/GarvitaKochar06/Kivo. Browser journal entries and passphrases are outside git. No hosted app or published APK is included.
