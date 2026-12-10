#!/usr/bin/env python3
"""
query-graph.py  —  LightRAG v1.5.x
Query the auto-linux knowledge graph.

Usage:
    .venv/bin/python query-graph.py "What commands are in day 3?"
    .venv/bin/python query-graph.py "How does Ethereum differ from Bitcoin?" --mode global
    .venv/bin/python query-graph.py          # interactive REPL
"""

import os
import sys
import asyncio
import argparse
from pathlib import Path

SCRIPT_DIR  = Path(__file__).parent.resolve()
STORAGE_DIR = SCRIPT_DIR / "storage"

LLM_MODEL   = os.environ.get("LLM_MODEL",   "llama3.2")
EMBED_MODEL = os.environ.get("EMBED_MODEL",  "nomic-embed-text")
EMBED_DIM   = int(os.environ.get("EMBED_DIM", "768"))

QUERY_MODES = {
    "local":  "Precise answers about specific entities",
    "global": "Big-picture summaries across the whole graph",
    "hybrid": "Local + global combined (default, best for most questions)",
    "naive":  "Plain vector search — no graph traversal",
    "mix":    "All modes combined — most thorough, slowest",
}


async def ollama_llm(prompt, system_prompt=None, history_messages=None, **kwargs):
    import ollama as ol
    messages = []
    if system_prompt:
        messages.append({"role": "system", "content": system_prompt})
    if history_messages:
        messages.extend(history_messages)
    messages.append({"role": "user", "content": prompt})
    return ol.chat(model=LLM_MODEL, messages=messages)["message"]["content"]


async def ollama_embed(texts):
    import ollama as ol
    return [ol.embeddings(model=EMBED_MODEL, prompt=t)["embedding"] for t in texts]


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


async def ask(rag, question: str, mode: str):
    from lightrag import QueryParam
    print(f"\n🔍 {question}")
    print(f"   mode: {mode}  —  {QUERY_MODES.get(mode,'')}")
    print(f"   {'─'*50}")
    result = await rag.aquery(question, param=QueryParam(mode=mode))
    print(result)
    print()


async def interactive(rag):
    mode = "hybrid"
    print("\n🧠 auto-linux Knowledge Graph  —  Interactive Mode")
    print("   Commands: 'mode <name>' to switch, 'modes' to list, 'quit' to exit\n")
    while True:
        try:
            line = input(f"[{mode}] > ").strip()
        except (EOFError, KeyboardInterrupt):
            print("\nBye!")
            break
        if not line:
            continue
        if line.lower() in ("quit", "exit", "q"):
            print("Bye!")
            break
        if line.lower() == "modes":
            for m, d in QUERY_MODES.items():
                marker = " ◀" if m == mode else ""
                print(f"  {m:<8} {d}{marker}")
            continue
        if line.lower().startswith("mode "):
            new = line.split()[1]
            if new in QUERY_MODES:
                mode = new
                print(f"  → mode: {mode}")
            else:
                print(f"  Unknown. Options: {', '.join(QUERY_MODES)}")
            continue
        await ask(rag, line, mode)


async def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("question", nargs="?")
    parser.add_argument("--mode", default="hybrid", choices=list(QUERY_MODES))
    args = parser.parse_args()

    if not STORAGE_DIR.exists():
        print(f"❌ No graph found at {STORAGE_DIR}")
        print("   Run: bash build-graph.sh  first.")
        sys.exit(1)

    print("🔧 Loading knowledge graph...")
    rag = make_rag()
    await rag.initialize_storages()

    if args.question:
        await ask(rag, args.question, args.mode)
    else:
        await interactive(rag)


if __name__ == "__main__":
    asyncio.run(main())
