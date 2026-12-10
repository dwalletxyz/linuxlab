#!/usr/bin/env bash
# =============================================================================
# setup-lightrag.sh
# Sets up LightRAG + Ollama for the auto-linux knowledge graph
# Run once: bash setup-lightrag.sh
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
KG_DIR="$SCRIPT_DIR"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info()    { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

echo ""
echo "============================================="
echo "  auto-linux  →  LightRAG Knowledge Graph"
echo "============================================="
echo ""

# ---------------------------------------------------------------------------
# 1. Install Ollama
# ---------------------------------------------------------------------------
info "Checking Ollama..."
if ! command -v ollama &>/dev/null; then
    info "Installing Ollama..."
    curl -fsSL https://ollama.com/install.sh | sh
    info "Ollama installed."
else
    info "Ollama already installed: $(ollama --version)"
fi

# Start Ollama service (background, idempotent)
if ! pgrep -x ollama &>/dev/null; then
    info "Starting Ollama service..."
    ollama serve &>/tmp/ollama.log &
    sleep 3
fi

# Pull the LLM model used for extraction
LLM_MODEL="${LLM_MODEL:-llama3.2}"
info "Pulling LLM model: $LLM_MODEL  (this may take a few minutes)..."
ollama pull "$LLM_MODEL"

# Pull a lightweight embedding model
EMBED_MODEL="${EMBED_MODEL:-nomic-embed-text}"
info "Pulling embedding model: $EMBED_MODEL..."
ollama pull "$EMBED_MODEL"

# ---------------------------------------------------------------------------
# 2. Install uv (fast Python package manager)
# ---------------------------------------------------------------------------
info "Checking uv..."
if ! command -v uv &>/dev/null; then
    info "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
fi
info "uv: $(uv --version)"

# ---------------------------------------------------------------------------
# 3. Create Python venv and install LightRAG
# ---------------------------------------------------------------------------
VENV_DIR="$KG_DIR/.venv"
info "Creating Python virtual environment at $VENV_DIR..."
uv venv "$VENV_DIR" --python python3

info "Installing LightRAG and dependencies..."
uv pip install --python "$VENV_DIR/bin/python" \
    "lightrag-hku[api]" \
    ollama \
    pypdf2 \
    python-docx \
    tiktoken \
    tqdm

# ---------------------------------------------------------------------------
# 4. Create the working storage directory
# ---------------------------------------------------------------------------
mkdir -p "$KG_DIR/storage"
mkdir -p "$KG_DIR/logs"

info "Setup complete!"
echo ""
echo "Next steps:"
echo "  1. Build the knowledge graph:  bash $KG_DIR/build-graph.sh"
echo "  2. Launch the WebUI:           bash $KG_DIR/start-webui.sh"
echo ""
