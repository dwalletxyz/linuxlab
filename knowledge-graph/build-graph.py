#!/usr/bin/env python3
"""
build-graph.py
Ingests every file from the auto-linux project into LightRAG
and builds a full knowledge graph.

Usage:
    .venv/bin/python build-graph.py [--dry-run]
"""

import os
import sys
import asyncio
import argparse
from pathlib import Path
from tqdm import tqdm

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
SCRIPT_DIR  = Path(__file__).parent.resolve()
PROJECT_ROOT = SCRIPT_DIR.parent
STORAGE_DIR  = SCRIPT_DIR / "storage"
LOGS_DIR     = SCRIPT_DIR / "logs"

LLM_MODEL   = os.environ.get("LLM_MODEL",   "llama3.2")
EMBED_MODEL = os.environ.get("EMBED_MODEL",  "nomic-embed-text")
OLLAMA_HOST = os.environ.get("OLLAMA_HOST",  "http://localhost:11434")

# File extensions to ingest
INCLUDE_EXTENSIONS = {".md", ".sh", ".txt"}

# Directories to skip entirely
SKIP_DIRS = {".git", ".venv", "__pycache__", "storage", "logs", "generated"}

# Files to skip (too noisy or binary)
SKIP_FILES = {"progress.json"}

# ---------------------------------------------------------------------------
# Collect files
# ---------------------------------------------------------------------------
def collect_files(root: Path) -> list[Path]:
    files = []
    for path in sorted(root.rglob("*")):
        if path.is_file():
            # Skip unwanted directories
            parts = set(path.parts)
            if parts & {str(SCRIPT_DIR / d) for d in SKIP_DIRS}:
                continue
            if any(d in path.parts for d in SKIP_DIRS):
                continue
            if path.name in SKIP_FILES:
                continue
            if path.suffix in INCLUDE_EXTENSIONS:
                files.append(path)
    return files


def file_to_document(path: Path) -> str:
    """
    Wraps a file's content with rich metadata so the LLM can build
    a richer knowledge graph.
    """
    relative = path.relative_to(PROJECT_ROOT)
    try:
        content = path.read_text(encoding="utf-8", errors="replace")
    except Exception as e:
        return ""

    # Determine the day/topic from the path
    parts = relative.parts
    day_tag = ""
    for p in parts:
        if p.startswith("day-"):
            day_tag = p
            break

    header = f"""# Document: {relative}
# Type: {path.suffix.lstrip('.').upper()} file
# Topic area: {day_tag or 'general'}
# Project: auto-linux / linux-master-lab

"""
    return header + content


# ---------------------------------------------------------------------------
# LightRAG setup
# ---------------------------------------------------------------------------
def make_rag(storage_dir: Path):
    from lightrag import LightRAG, QueryParam
    from lightrag.llm.ollama import ollama_model_complete, ollama_embed
    from lightrag.utils import EmbeddingFunc

    async def llm_func(prompt, system_prompt=None, history_messages=[], **kwargs):
        import ollama as ol
        messages = []
        if system_prompt:
            messages.append({"role": "system", "content": system_prompt})
        messages += history_messages
        messages.append({"role": "user", "content": prompt})
        response = ol.chat(model=LLM_MODEL, messages=messages)
        return response["message"]["content"]

    async def embed_func(texts: list[str]) -> list[list[float]]:
        import ollama as ol
        embeddings = []
        for text in texts:
            resp = ol.embeddings(model=EMBED_MODEL, prompt=text)
            embeddings.append(resp["embedding"])
        return embeddings

    rag = LightRAG(
        working_dir=str(storage_dir),
        llm_model_func=llm_func,
        embedding_func=EmbeddingFunc(
            embedding_dim=768,
            max_token_size=8192,
            func=embed_func,
        ),
    )
    return rag


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
async def main(dry_run: bool):
    STORAGE_DIR.mkdir(parents=True, exist_ok=True)
    LOGS_DIR.mkdir(parents=True, exist_ok=True)

    files = collect_files(PROJECT_ROOT)
    print(f"\n📁 Found {len(files)} files to ingest from {PROJECT_ROOT}\n")

    if dry_run:
        for f in files:
            print(f"  [dry-run] {f.relative_to(PROJECT_ROOT)}")
        print("\nDry run complete. No data was written.")
        return

    # Verify Ollama is reachable
    import httpx
    try:
        r = httpx.get(f"{OLLAMA_HOST}/api/tags", timeout=5)
        r.raise_for_status()
        models = [m["name"] for m in r.json().get("models", [])]
        print(f"✅ Ollama reachable. Available models: {', '.join(models) or 'none pulled yet'}")
    except Exception as e:
        print(f"❌ Cannot reach Ollama at {OLLAMA_HOST}: {e}")
        print("   Run: ollama serve  — in a separate terminal, then retry.")
        sys.exit(1)

    print("🔧 Initializing LightRAG...")
    rag = make_rag(STORAGE_DIR)

    # Group files into batches for progress display
    documents = []
    skipped = []
    for path in files:
        doc = file_to_document(path)
        if doc.strip():
            documents.append((path, doc))
        else:
            skipped.append(path)

    if skipped:
        print(f"⚠️  Skipped {len(skipped)} empty/unreadable files")

    print(f"\n🚀 Ingesting {len(documents)} documents into the knowledge graph...\n")

    log_path = LOGS_DIR / "ingest.log"
    errors = []

    with open(log_path, "w") as logf:
        logf.write(f"auto-linux knowledge graph ingestion\n")
        logf.write(f"Files: {len(documents)}\n\n")

        for path, doc in tqdm(documents, desc="Building graph", unit="file"):
            rel = path.relative_to(PROJECT_ROOT)
            try:
                await rag.ainsert(doc)
                logf.write(f"OK  {rel}\n")
            except Exception as e:
                msg = f"ERR {rel}: {e}"
                logf.write(msg + "\n")
                errors.append(msg)
                tqdm.write(f"  ⚠️  {msg}")

    print(f"\n{'='*55}")
    print(f"✅ Knowledge graph built!")
    print(f"   Documents ingested : {len(documents) - len(errors)}")
    print(f"   Errors             : {len(errors)}")
    print(f"   Storage            : {STORAGE_DIR}")
    print(f"   Log                : {log_path}")
    print(f"{'='*55}\n")

    if errors:
        print("Errors encountered:")
        for e in errors:
            print(f"  {e}")

    print("Next: run  bash start-webui.sh  to explore the graph visually.")
    print('Or query directly:')
    print('  .venv/bin/python query-graph.py "What commands are used for file permissions?"')
    print()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Build auto-linux knowledge graph with LightRAG")
    parser.add_argument("--dry-run", action="store_true", help="List files without ingesting")
    args = parser.parse_args()
    asyncio.run(main(dry_run=args.dry_run))
