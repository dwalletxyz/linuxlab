#!/bin/bash
# ============================================================
# Linux Master Lab — Web Translation Viewer
# ============================================================
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT=8765
URL="http://localhost:$PORT"

# Kill any old instance on the same port
fuser -k ${PORT}/tcp 2>/dev/null

echo ""
echo "  🌍 Linux Master Lab — Translation Viewer"
echo "  ─────────────────────────────────────────"
echo "  Starting server on port $PORT..."
echo ""

# Open browser (try common Kali browsers)
(sleep 1
  if   command -v xdg-open  &>/dev/null; then xdg-open  "$URL"
  elif command -v firefox   &>/dev/null; then firefox   "$URL" &
  elif command -v chromium  &>/dev/null; then chromium  "$URL" &
  fi
) &

cd "$DIR"
python3 server.py
