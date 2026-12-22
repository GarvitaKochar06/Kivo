# Current architecture

Flutter Home → Day (in-memory Dart ledger) → sample entries and optional manual expenses.

Browser demo → POST /demo/summary → Pydantic validation → IST date filter → posted entries by unique reference → integer-paise totals. Merchant labels stay in the browser. No database or bank API.

Opening paise denotes the start of the selected day. Internal transfers mean movements among accounts included in a consolidated balance. Pending and failed entries do not affect totals. This contract accepts a single snapshot, not status updates.

Future provider adapters should normalize mock, CSV, sandbox and authorized read-only events before reconciliation. Add isolated user storage and consent records before real data.
