# Kivo | Banking preview

A Flutter prototype for tracking a day of expenses in Indian rupees. Run the sample timeline or unlock a separate, locally encrypted journal.

[Android builds](https://github.com/GarvitaKochar06/Kivo/actions/workflows/android.yml) · [Setup](SETUP.md) · [Model evaluation](ml/README.md) · [Privacy](SECURITY.md) · [Roadmap](ROADMAP.md)

## Try the sample day

Open [the HTML demo](design/demo.html) locally in a browser or run the Flutter build. Follow Morning → Coffee → Blinkit → Evening. Starting from a ₹1,00,000 salary, the three purchases leave ₹97,900. Change the daily limit or add a test purchase. This walkthrough resets on reload.

## Banking in Flutter

Open Banking and allow the demo account for this session. Sync one purchase at a time, then disconnect to clear the simulated feed. No real account is linked.

Choose Try a sample statement or select the [CSV fixture](design/sample-statement.csv). Create or unlock a local test journal, review the entries and confirm import. In an empty journal the four entries net INR 97,900. Kivo calculates the total from entries and ignores the Balance column. Check for transfers and manually entered duplicates before confirming. Use synthetic data only.

## Use My journal in Flutter

1. Select **Open my journal** and create a unique test passphrase of at least 12 characters. Use synthetic transactions only.
2. Choose the date, add income or expenses and set the daily budget. Tap an entry to edit or remove it. Select a suggested category to apply it.
3. Try **⋮ → Import sample CSV → Load example → Review → Import**. The four rows appear on 1 April 2026. Repeated references are skipped and conflicts reject the batch.
4. Expand **7-day spending** for a comparison with the previous week and repeat purchases. **Daily briefing** shows today’s opening balance, income and expenses.
5. Use **⋮ → Export encrypted backup**. Restore on the creation screen of an empty journal using the passphrase that protected that file. Old copies keep their old passphrase after rotation.
6. On Android only, **⋮ → Daily reminders** schedules two optional check-ins in IST. Notification text leaves amounts and merchants inside the journal. Delivery times can vary.

## Boundaries

This is a debug preview. The balance reflects manual entries. No bank connection, payment execution or cloud account is provided. The separate FastAPI demo calculates sample summaries without accessing the encrypted journal. The HTML demo has no journal features.

Each CI run may use a different debug signing key. Back up and verify a restore before changing installations or clearing app storage. Never enter a bank PIN, OTP or banking password.
