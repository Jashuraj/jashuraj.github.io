#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PORT="$(python3 -c "import socket; s=socket.socket(); s.bind(('127.0.0.1',0)); print(s.getsockname()[1]); s.close()")"
URL="http://127.0.0.1:${PORT}/index.html"
if command -v xdg-open >/dev/null 2>&1; then
  (sleep 0.4 && xdg-open "$URL" >/dev/null 2>&1) &
elif command -v open >/dev/null 2>&1; then
  (sleep 0.4 && open "$URL" >/dev/null 2>&1) &
fi
exec python3 -m http.server "$PORT" --bind 127.0.0.1 >/dev/null 2>&1
