"""Run the compiled Spendex web preview on the same loopback origin each time."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from functools import partial

class PreviewHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        super().end_headers()


if __name__ == "__main__":
    base = Path(__file__).resolve().parent
    root = base / "mobile" / "build" / "web"
    if not root.is_dir():
        root = base / "web"
    if not (root / "main.dart.js").is_file():
        raise SystemExit("Build the Flutter web app first. See SETUP.md.")
    try:
        server = ThreadingHTTPServer(("127.0.0.1", 3106),
                                     partial(PreviewHandler, directory=str(root)))
    except OSError:
        raise SystemExit("Port 3106 unavailable. Check whether the preview is already running.")
    with server:
        print("Spendex preview at http://127.0.0.1:3106/   Press Ctrl+C to stop.")
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
