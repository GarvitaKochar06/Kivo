# Demo boundaries

Local synthetic examples only. The sample day has no login, persistent storage, real accounts, banking permissions, payment actions or tokens. Never expose this development API publicly. Masking hides displayed amounts only. Do not enter personal financial data.

Before handling private records require authentication, authorization tests, encrypted storage, secret management, explicit consent, deletion and revocation. Do not collect passwords, PINs or authentication codes from financial institutions. Verify provider eligibility and policies.

The optional Flutter journal stores a single encrypted JSON document using AES-GCM and PBKDF2-HMAC-SHA256 via the cryptography package. Web stores ciphertext in localStorage, Android uses an unverified private preferences bridge. Journal entries never go to the demo API. A lock button and background lifecycle handler clear the active book. Use only synthetic records while testing. No backup, passphrase recovery or independent security review. Clearing browser storage loses the journal. A local web origin is only as trustworthy as the server using that port.

