#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PORT="${1:-8080}"
echo "Starting JASHU RAJ CASE 1 - Devanagari at http://127.0.0.1:${PORT}/index.html"
if command -v xdg-open >/dev/null 2>&1; then
  (sleep 1 && xdg-open "http://127.0.0.1:${PORT}/index.html") &
elif command -v open >/dev/null 2>&1; then
  (sleep 1 && open "http://127.0.0.1:${PORT}/index.html") &
fi
exec python3 -m http.server "$PORT" --bind 127.0.0.1
