# Spendex 1.2 · Android test guide

Use only made-up records. This is a debug build. The balance is calculated from the journal.

## Before installation

This build installs separately from the original app. Export the encrypted file on the old device, then select Restore backup in Spendex before creating a new journal. Keep the original until you have verified the restored entries.

If an earlier Spendex is installed, export a .spendex backup from My journal → ⋮ → Export encrypted backup. Keep your passphrase. Verify the backup by restoring it in an empty test journal on another device or browser profile before replacing anything. Debug signing keys can change between builds. If installation fails, keep the old app and its data until you have verified the backup.

## First five minutes

| Action | Expected result |
| --- | --- |
| Open Home, choose Evening | The demo shows INR 97,900. |
| Open Banking → Try 61 days of entries | The journal opens. Create a test passphrase of 12 or more characters. |
| Review the 93 entries, then tap Import | An empty journal shows INR 171,554 on 30 April 2026. |
| Expand 7-day spending | Look for the 29 April expense and a regression estimate of INR 4,577.95. |
| Ask Spendex about Blinkit | The answer covers the selected month up to the selected date. |
| Set a monthly target, lock, unlock, select April 2026 again | The target is still present. |
| Reopen the same history | All 93 matching references are skipped. |
| Home → Add receipt → Try sample receipt | Verify Coffee House and INR 250 before saving. Cancel to keep the journal unchanged. |
| Add receipt → Read photo on device | Try a mock English receipt with a line reading Grand Total INR 250.00. Correct any OCR errors. |
| Journal → ⋮ → Daily reminders | Try denial and retry, then check morning and evening times in IST. Notifications omit balances. |

## Encrypted files and manual sync

Use My journal → ⋮ → Export encrypted backup. Choose a private folder on the device or in an installed cloud drive. The app may lock when Android opens the picker. Check that the file exists and that your provider has finished syncing.

On an empty journal, choose Restore backup. With an existing journal, lock it first and choose Verify or merge backup. Select the file, unlock the destination journal, then enter the file's passphrase. Review counts. Close to verify without changes, or deselect unwanted records and confirm Merge. Local versions win when IDs, budget dates or target months conflict. Missing budget dates and targets are included in a confirmed merge. Records with different IDs may represent the same purchase. Old files may bring back deleted records. Export a new copy for the other device. No automatic cloud account sync runs in the background.

If something fails, note the phone model, Android version, screen, action and error. Do not send passwords, backup files, account numbers, OTPs or real statements.
