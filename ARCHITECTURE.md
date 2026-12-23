# Current architecture

Flutter Home → Day (in-memory Dart ledger) → sample entries and optional manual expenses.

Browser demo → POST /demo/summary → Pydantic validation → IST date filter → posted entries by unique reference → integer-paise totals. Merchant labels stay in the browser. No database or bank API.

Opening paise denotes the start of the selected day. Internal transfers mean movements among accounts included in a consolidated balance. Pending and failed entries do not affect totals. This contract accepts a single snapshot, not status updates.

Future provider adapters should normalize mock, CSV, sandbox and authorized read-only events before reconciliation. Add isolated user storage and consent records before real data.

Flutter journal → Book → IST Snapshot. Vault seals the full Book, including per-date budgets, before storage through a conditional platform adapter. Sample Day remains in memory. Recorded balance starts at zero and accumulates all manual entries through the selected date.

Journal tools include encrypted export, empty-slot restore, local erase and passphrase rotation. Platform adapters use browser file APIs or Android document intents. Android check-ins use approximate system alarms with an explicit receiver. Spendex keeps the journal encrypted while locked. No background decryption is needed for reminders.

Manual input and sample CSV import share the local classifier. SpendingReview computes date-limited statistics and a four-week forecast baseline. ml/evaluate.dart uses the same functions on synthetic datasets.

## Banking preview

Banking keeps the simulated account in memory. Statement selection precedes journal unlock and local review. Only confirmed imports enter the journal.
