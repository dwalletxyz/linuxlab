# auto-linux Knowledge Graph

Built with **[LightRAG](https://github.com/HKUDS/LightRAG)** (EMNLP 2025) — a graph-based RAG system that extracts entities and relationships from your documents and builds a queryable, visual knowledge graph.

## What gets indexed

Every `.md`, `.sh`, and `.txt` file in the `auto-linux` project:

| Source | Content |
|--------|---------|
| `linux-master-lab/README.md` | Lab overview and structure |
| `day-01` → `day-14` exercise scripts | Linux commands, techniques per day |
| `day-10-crypto/notes/` | Crypto concepts, algorithms |
| `day-10-crypto/blockchain/` | Bitcoin, Ethereum, Solana details |
| `challenges/` | Recon, log analysis, hash cracking |
| `daily-command-line.md` | Daily command reference |
| `mastering-linux-mastery.md` | High-level learning path |
| All translation files | Multi-language content (fr, id, ja, km, ko, zh) |

## Quick start

### Step 1 — Install everything (once)

```bash
cd knowledge-graph
bash setup-lightrag.sh
```

This installs:
- **Ollama** (local LLM runtime, no API key needed)
- **llama3.2** — used for entity/relationship extraction
- **nomic-embed-text** — used for embeddings
- **LightRAG** Python package + dependencies

### Step 2 — Build the knowledge graph

```bash
bash build-graph.sh
```

This walks the entire project, feeds every file into LightRAG, and writes the graph to `storage/`. Takes 10–30 minutes depending on your hardware (runs fully locally).

Preview what will be ingested without building:
```bash
bash build-graph.sh --dry-run
```

### Step 3 — Explore visually

```bash
bash start-webui.sh
```

Open **http://localhost:9621** in your browser. You'll see:
- The knowledge graph with nodes (entities) and edges (relationships)
- A chat interface to query across all documents
- Document management to add/remove files

### Query from the terminal

```bash
# Interactive mode
bash query-graph.sh

# Single question
bash query-graph.sh "What commands are covered in day 3?"
bash query-graph.sh "How does Ethereum key generation differ from Bitcoin?" --mode global
bash query-graph.sh "What is the purpose of the challenges?" --mode hybrid
```

## Query modes

| Mode | Best for |
|------|----------|
| `local` | Precise, narrow questions about specific entities |
| `global` | Big-picture summaries across the whole graph |
| `hybrid` | Most questions — combines local + global (default) |
| `mix` | Deepest answers, slowest |
| `naive` | Plain vector search, no graph (baseline) |

## Directory layout

```
knowledge-graph/
├── setup-lightrag.sh   # One-time install
├── build-graph.sh      # Build / rebuild the graph
├── build-graph.py      # Python ingestion script
├── start-webui.sh      # Launch LightRAG WebUI
├── query-graph.sh      # Terminal query wrapper
├── query-graph.py      # Python query script
├── storage/            # LightRAG graph data (created after build)
├── logs/               # Ingestion logs
└── .venv/              # Python virtual environment
```

## Customization

**Change the LLM model:**
```bash
LLM_MODEL=qwen2.5 bash build-graph.sh
```

**Add new files:** Just re-run `bash build-graph.sh` — LightRAG deduplicates by content.

**Use a different embedding model:**
```bash
EMBED_MODEL=mxbai-embed-large bash build-graph.sh
```

## How LightRAG works

1. **Chunk** — splits documents into overlapping text chunks
2. **Extract** — LLM extracts entities (commands, concepts, tools) and relationships
3. **Index** — stores in a graph (entities = nodes, relationships = edges) + vector store
4. **Query** — retrieval combines graph traversal with vector similarity for richer answers than plain RAG
