# Decisions

- Flutter for the mobile experience and web preview. Android tooling is still needed for APK testing.
- A separate HTML demo keeps the day interactive on devices without Flutter. It calls FastAPI when served at the API root and computes locally when opened as a file.
- No persistent storage for this early demo. Data loss on refresh is intentional until privacy and encrypted storage are implemented.
- The gross daily budget counts posted expenses. Refunds affect balance separately. Conflicting references require review.
- Manual demo expenses apply to every simulated stage. Implement real timestamps before persistent use.

- The Flutter journal is separate from the disposable walkthrough. Use local encryption and platform adapters. Shared preferences package was removed because its transitive build hook could not run under Windows Application Control. No system security settings changed.

- Journal backups reuse the encrypted document and require its original passphrase. Restoration requires an empty slot to prevent replacing existing entries.
- Category suggestions can abstain. Keep the app threshold conservative and require explicit selection during manual entry. CSV rows are reviewed as a batch.
- Daily check-ins contain no amounts. Android delivery is approximate. The Flutter journal shows the figures after unlock.
- GitHub Actions is approved for free public-runner tests and debug APK generation. User approval is still required for external deployment, real data and paid services.

## Banking preview

Keep demo sync independent of journal imports. Source balances are informational and excluded from ledger calculations.
