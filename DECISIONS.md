# Decisions

- Flutter for the mobile experience and web preview. Android tooling is still needed for APK testing.
- A separate HTML demo keeps the day interactive on devices without Flutter. It calls FastAPI when served at the API root and computes locally when opened as a file.
- No persistent storage for this early demo. Data loss on refresh is intentional until privacy and encrypted storage are implemented.
- The gross daily budget counts posted expenses. Refunds affect balance separately. Conflicting references require review.
- Manual demo expenses apply to every simulated stage. Implement real timestamps before persistent use.

- The Flutter journal is separate from the disposable walkthrough. Use local encryption and platform adapters. Shared preferences package was removed because its transitive build hook could not run under Windows Application Control. No system security settings changed.
