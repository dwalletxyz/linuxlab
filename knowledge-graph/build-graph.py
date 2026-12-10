#!/usr/bin/env python3
"""
build-graph.py  —  LightRAG v1.5.x
Ingests every file from the auto-linux project and builds a knowledge graph.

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
SCRIPT_DIR   = Path(__file__).parent.resolve()
PROJECT_ROOT = SCRIPT_DIR.parent
STORAGE_DIR  = SCRIPT_DIR / "storage"
LOGS_DIR     = SCRIPT_DIR / "logs"

LLM_MODEL   = os.environ.get("LLM_MODEL",   "llama3.2")
EMBED_MODEL = os.environ.get("EMBED_MODEL",  "nomic-embed-text")
OLLAMA_HOST = os.environ.get("OLLAMA_HOST",  "http://localhost:11434")
EMBED_DIM   = int(os.environ.get("EMBED_DIM", "768"))

INCLUDE_EXTENSIONS = {".md", ".sh", ".txt"}
SKIP_DIRS  = {".git", ".venv", "__pycache__", "storage", "logs", "generated",
              "knowledge-graph"}
SKIP_FILES = {"progress.json"}

# ---------------------------------------------------------------------------
# File collection
# ---------------------------------------------------------------------------
def collect_files(root: Path) -> list[Path]:
    files = []
    for path in sorted(root.rglob("*")):
        if not path.is_file():
            continue
        if any(d in path.parts for d in SKIP_DIRS):
            continue
        if path.name in SKIP_FILES:
            continue
        if path.suffix in INCLUDE_EXTENSIONS:
            files.append(path)
    return files


def file_to_document(path: Path) -> str:
    relative = path.relative_to(PROJECT_ROOT)
    try:
        content = path.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return ""
    if not content.strip():
        return ""

    day_tag = next((p for p in relative.parts if p.startswith("day-")), "general")

    header = (
        f"# Document: {relative}\n"
        f"# Type: {path.suffix.lstrip('.').upper()} file\n"
        f"# Topic: {day_tag}\n"
        f"# Project: auto-linux / linux-master-lab\n\n"
    )
    return header + content


# ---------------------------------------------------------------------------
# LLM + Embedding functions for Ollama
# ---------------------------------------------------------------------------
async def ollama_llm(prompt, system_prompt=None, history_messages=None, **kwargs):
    import ollama as ol
    messages = []
    if system_prompt:
        messages.append({"role": "system", "content": system_prompt})
    if history_messages:
        messages.extend(history_messages)
    messages.append({"role": "user", "content": prompt})
    response = ol.chat(model=LLM_MODEL, messages=messages)
    return response["message"]["content"]


async def ollama_embed(texts: list[str]) -> list[list[float]]:
    import ollama as ol
    result = []
    for text in texts:
        resp = ol.embeddings(model=EMBED_MODEL, prompt=text)
        result.append(resp["embedding"])
    return result


def make_rag():
    from lightrag import LightRAG
    from lightrag.utils import EmbeddingFunc

    return LightRAG(
        working_dir=str(STORAGE_DIR),
        llm_model_func=ollama_llm,
        embedding_func=EmbeddingFunc(
            embedding_dim=EMBED_DIM,
            max_token_size=8192,
            func=ollama_embed,
        ),
    )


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
        print(f"\nDry run complete — {len(files)} files, nothing written.")
        return

    # Verify Ollama
    import httpx
    try:
        r = httpx.get(f"{OLLAMA_HOST}/api/tags", timeout=5)
        r.raise_for_status()
        models = [m["name"] for m in r.json().get("models", [])]
        print(f"✅ Ollama running. Models: {', '.join(models) or 'none'}")
    except Exception as e:
        print(f"❌ Cannot reach Ollama at {OLLAMA_HOST}: {e}")
        print("   Start it with: ollama serve")
        sys.exit(1)

    print("🔧 Initializing LightRAG...")
    rag = make_rag()
    await rag.initialize_storages()

    documents = [(p, file_to_document(p)) for p in files]
    documents = [(p, d) for p, d in documents if d.strip()]
    skipped   = len(files) - len(documents)
    if skipped:
        print(f"⚠️  Skipped {skipped} empty/unreadable files")

    print(f"🚀 Ingesting {len(documents)} documents...\n")

    log_path = LOGS_DIR / "ingest.log"
    errors   = []

    with open(log_path, "w") as logf:
        logf.write(f"auto-linux knowledge graph — {len(documents)} files\n\n")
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
    print(f"   Ingested : {len(documents) - len(errors)}")
    print(f"   Errors   : {len(errors)}")
    print(f"   Storage  : {STORAGE_DIR}")
    print(f"   Log      : {log_path}")
    print(f"{'='*55}\n")

    if errors:
        print("Errors:")
        for e in errors[:10]:
            print(f"  {e}")

    print("Next steps:")
    print("  Visual WebUI  →  bash start-webui.sh  →  http://localhost:9621")
    print('  Terminal query→  bash query-graph.sh "What is chmod?"')


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    asyncio.run(main(dry_run=args.dry_run))
