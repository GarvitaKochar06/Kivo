# Demo boundaries

Local synthetic examples only. The sample day has no login, persistent storage, real accounts, banking permissions, payment actions or tokens. Never expose this development API publicly. Masking hides displayed amounts only. Do not enter personal financial data.

Before handling private records require authentication, authorization tests, encrypted storage, secret management, explicit consent, deletion and revocation. Do not collect passwords, PINs or authentication codes from financial institutions. Verify provider eligibility and policies.

The optional Flutter journal stores a single encrypted JSON document using AES-GCM and PBKDF2-HMAC-SHA256 via the cryptography package. Web stores ciphertext in localStorage, Android uses an unverified private preferences bridge. Journal entries never go to the demo API. A lock button and background lifecycle handler clear the active book. Use only synthetic records while testing. Manual encrypted export is available. There is no passphrase recovery or independent security review. Clearing browser storage loses the journal. A local web origin is only as trustworthy as the server using that port.


## Backup and reminders

Restore accepts a version 1 Spendex file up to 5 MiB, authenticates and parses it, validates entries and budgets, then asks for confirmation. Only an empty storage slot accepts a restore. Passphrase changes re-encrypt the active journal. Existing exports remain independent and are not erased by clearing the current journal. Web writes compare the prior ciphertext under a browser lock. Keep a current export in a safe location. The browser needs Web Locks support.

Erasure requires an unlocked journal, the current passphrase and the word ERASE. It removes the local copy only. Scheduled reminders on Android store times separately from the encrypted journal. Reminders are disabled by default. No notification access, SMS or banking permissions are requested.

CSV import accepts only the sample format. Never paste private bank statements. The review screen displays row details. Reference matching does not reconcile manually entered duplicates or payments with different references.

## Banking preview

Use synthetic statements only. Never commit financial exports. Provider onboarding and separate user consent are required before live access.

## Receipt preview

Use synthetic images only. The Android document picker grants access to a selected image. Bundled ML Kit runs recognition on the device. Draft details require confirmation before journal storage. Backups contain goals and entries. Avoid sharing backups, screenshots and passphrases.
