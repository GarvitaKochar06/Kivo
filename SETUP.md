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

Run dart tool/check_book.dart from mobile after flutter pub get. Keep the same browser profile, exact hostname and port 3106 between sessions. The test port 3110 is separate. Restart the local preview from the Kivo folder using python -m http.server 3106 --bind 127.0.0.1 --directory mobile/build/web after building.
