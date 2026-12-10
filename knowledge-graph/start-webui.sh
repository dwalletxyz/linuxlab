#!/usr/bin/env bash
# =============================================================================
# start-webui.sh
# Launches the LightRAG Web UI for visual graph exploration
# Open http://localhost:9621 in your browser
# =============================================================================
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_BIN="$SCRIPT_DIR/.venv/bin"

if [[ ! -x "$VENV_BIN/python" ]]; then
    echo "Virtual environment not found. Run: bash setup-lightrag.sh first."
    exit 1
fi

# Ensure Ollama is running
if ! pgrep -x ollama &>/dev/null; then
    echo "Starting Ollama service..."
    ollama serve &>/tmp/ollama.log &
    sleep 3
fi

LLM_MODEL="${LLM_MODEL:-llama3.2}"
EMBED_MODEL="${EMBED_MODEL:-nomic-embed-text}"

export LLM_MODEL EMBED_MODEL

echo ""
echo "🌐 Starting LightRAG Web UI..."
echo "   Open: http://localhost:9621"
echo "   Press Ctrl+C to stop."
echo ""

"$VENV_BIN/lightrag-server" \
    --working-dir "$SCRIPT_DIR/storage" \
    --llm-binding ollama \
    --llm-model "$LLM_MODEL" \
    --embedding-binding ollama \
    --embedding-model "$EMBED_MODEL" \
    --host 0.0.0.0 \
    --port 9621
