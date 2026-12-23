<img src="design/spendex.png" width="84" alt="Spendex logo">

# Spendex | Android preview

A Flutter prototype for tracking a day of expenses in Indian rupees. Run the sample timeline or unlock a separate, locally encrypted journal.

[Android builds](https://github.com/GarvitaKochar06/Spendex/actions/workflows/android.yml) · [Setup](SETUP.md) · [Model evaluation](ml/README.md) · [Privacy](SECURITY.md) · [Roadmap](ROADMAP.md)

## Try the sample day

Open [the HTML demo](design/demo.html) locally in a browser or run the Flutter build. Follow Morning → Coffee → Blinkit → Evening. Starting from a ₹1,00,000 salary, the three purchases leave ₹97,900. Change the daily limit or add a test purchase. This walkthrough resets on reload.

## Android 1.2

[Phone test checklist and encrypted file transfer](ANDROID_TEST.md). Banking includes the optional 61-day synthetic history. No separate download is required. Use the lock screen to verify or merge encrypted backup files.

## Banking in Flutter

Open Banking and allow the demo account for this session. Sync one purchase at a time, then disconnect to clear the simulated feed. No real account is linked.

Choose Try a sample statement or select the [CSV fixture](design/sample-statement.csv). Create or unlock a local test journal, review the entries and confirm import. In an empty journal the four entries net INR 97,900. Spendex calculates the total from entries and ignores the Balance column. Check for transfers and manually entered duplicates before confirming. Use synthetic data only.

## Explore planning and ML

Open **Insights → Forecast lab → 7-day spending** for a separate 28-day example. The offline [interactive model lab](ml/lab.html) compares trained models with simple baselines. See [training notes](ml/README.md) for test limitations.

1. Import [61 days of synthetic transactions](design/forecast-sample.csv) into an empty test journal. Select **30 April 2026**. Expect 93 records across both months and a balance of INR 171,554. All positive CSV credits start as income. Edit the 24 April Amazon credit to Refund for matching against the debit. No balance change is expected.
2. Expand the weekly review. The large Coffee House charge on 29 April should be flagged. Compare last month's spending, set a monthly savings target and inspect possible recurring payments. Monthly cash flow excludes opening balance. The daily allowance assumes no future bills. Purchases count against daily budgets even after refunds.
3. Try **Ask Spendex** with "Blinkit pe kitna kharcha?", "Aaj ka kharcha" or "Balance". This is a local keyword filter for the selected month or day. It does not understand arbitrary dates or complex financial advice.
4. **Add receipt** on the home page accepts sample or pasted text. Android can read a selected photo using bundled Latin-script ML Kit OCR. Review and correct every field. **Split a bill** calculates exact shares without sending money.
5. Goals saved inside My journal are part of the encrypted backup. Keep the latest backup and avoid opening newer journals in old builds. Demo goals reset on reload.

## Use My journal in Flutter

1. Select **Open my journal** and create a unique test passphrase of at least 12 characters. Use synthetic transactions only.
2. Choose the date, add income or expenses and set the daily budget. Tap an entry to edit or remove it. Select a suggested category to apply it.
3. Try **⋮ → Import sample CSV → Load example → Review → Import**. The four rows appear on 1 April 2026. Repeated references are skipped and conflicts reject the batch.
4. Expand **7-day spending** for a comparison with the previous week and repeat purchases. **Daily briefing** shows today’s opening balance, income and expenses.
5. Use **⋮ → Export encrypted backup**. Restore on the creation screen of an empty journal using the passphrase that protected that file. Old copies keep their old passphrase after rotation.
6. On Android only, **⋮ → Daily reminders** schedules two optional check-ins in IST. Notification text leaves amounts and merchants inside the journal. Delivery times can vary.

## Boundaries

This is a debug preview. The balance reflects saved entries and imports. No bank connection, payment execution or cloud account is provided. The separate FastAPI demo calculates sample summaries without accessing the encrypted journal. The HTML demo has no journal features.

Each CI run may use a different debug signing key. Back up and verify a restore before changing installations or clearing app storage. Never enter a bank PIN, OTP or banking password.
