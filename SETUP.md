# Local setup

From the repository root, with Python 3.12 in a virtual environment, run

```powershell
python -m pip install -r backend/requirements.txt
python -m unittest discover -s backend
python -m uvicorn backend.app:app --host 127.0.0.1 --port 3105
```

Visit http://127.0.0.1:3105/ for the demo, /docs for the API or /design for the options.

Flutter 3.50.4 was installed for this workspace under ../../work/flutter. With its bin directory on PATH, in a separate terminal run

```powershell
Set-Location mobile
flutter pub get
dart tool/check.dart
flutter test
flutter analyze
flutter build web --no-web-resources-cdn --no-wasm-dry-run
python -m http.server 3106 --bind 127.0.0.1 --directory build/web
```

Visit http://127.0.0.1:3106/ for the independent Flutter preview. Use an authorized development environment with Android SDK, JDK and a test device for Flutter Android builds. See PROGRESS for Windows limitations.

Run dart tool/check_book.dart from mobile after flutter pub get. Keep the same browser profile, exact hostname and port 3106 between sessions. The test port 3110 is separate. Restart the local preview from the Spendex folder using python -m http.server 3106 --bind 127.0.0.1 --directory mobile/build/web after building.

## Android debug builds

Select a successful run at https://github.com/GarvitaKochar06/Spendex/actions/workflows/android.yml while signed in. Download Spendex-debug under Artifacts and extract app-debug.apk. Artifacts are retained for seven days. This is a debug build with no production signing identity. Back up synthetic test data before changing builds.

## Further tests

From the repository root run:
    dart mobile/tool/check_import.dart
    dart mobile/tool/check_insights.dart
    dart ml/evaluate.dart

Open ml/report.html in a browser. For Flutter imports use a UTF-8 CSV of up to 500 transactions. See design/sample-statement.csv for debit and credit columns. Alternatively use reference,date,time,merchant,amount with signed INR amounts (positive income). Provide unique references. Use YYYY-MM-DD or DD/MM/YYYY and 24-hour HH:mm IST. Missing times default to midnight. Quote values containing commas. PDF and spreadsheet files are unsupported.

The optional preview.py launches an existing Flutter build on 127.0.0.1 port 3106. The standalone Spendex-web.zip contains preview.py and the compiled web directory. Extract the zip before running python preview.py. It contains no journal data.
