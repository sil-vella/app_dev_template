import os
import sys

# Treat this directory as the import root (same role as Dart `bin/`).
_bin_root = os.path.dirname(os.path.abspath(__file__))
if _bin_root not in sys.path:
    sys.path.insert(0, _bin_root)

from core.http.http_app import create_app


def main() -> None:
    app = create_app()
    port = int(os.environ.get("PORT", "5000"))
    app.run(
        host="0.0.0.0",
        port=port,
        debug=os.environ.get("FLASK_DEBUG") == "1",
    )


if __name__ == "__main__":
    main()
