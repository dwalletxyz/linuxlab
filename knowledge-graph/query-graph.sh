#!/usr/bin/env bash
# =============================================================================
# query-graph.sh
# Convenience wrapper for querying the knowledge graph from the terminal
#
# Usage:
#   bash query-graph.sh                              # interactive mode
#   bash query-graph.sh "What is chmod used for?"
#   bash query-graph.sh "How does Bitcoin key generation work?" --mode global
# =============================================================================
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV="$SCRIPT_DIR/.venv/bin/python"

if [[ ! -x "$VENV" ]]; then
    echo "Virtual environment not found. Run: bash setup-lightrag.sh first."
    exit 1
fi

if ! pgrep -x ollama &>/dev/null; then
    echo "Starting Ollama service..."
    ollama serve &>/tmp/ollama.log &
    sleep 3
fi

"$VENV" "$SCRIPT_DIR/query-graph.py" "$@"
