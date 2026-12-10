#!/usr/bin/env bash
# =============================================================================
# build-graph.sh
# Convenience wrapper — activates the venv and runs build-graph.py
# =============================================================================
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV="$SCRIPT_DIR/.venv/bin/python"

if [[ ! -x "$VENV" ]]; then
    echo "Virtual environment not found. Run: bash setup-lightrag.sh first."
    exit 1
fi

# Ensure Ollama is running
if ! pgrep -x ollama &>/dev/null; then
    echo "Starting Ollama service..."
    ollama serve &>/tmp/ollama.log &
    sleep 3
fi

echo "Building auto-linux knowledge graph..."
"$VENV" "$SCRIPT_DIR/build-graph.py" "$@"
