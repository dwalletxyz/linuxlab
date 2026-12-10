#!/usr/bin/env python3
"""
query-graph.py
Query the auto-linux knowledge graph from the terminal.

Usage:
    .venv/bin/python query-graph.py "What Linux commands are used for networking?"
    .venv/bin/python query-graph.py "Explain how Bitcoin address generation works" --mode global
    .venv/bin/python query-graph.py "What topics are covered in the challenges?" --mode hybrid
    .venv/bin/python query-graph.py  # interactive mode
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

QUERY_MODES = {
    "local":  "Answers from specific entities (best for precise, narrow questions)",
    "global": "Answers from broad themes across the graph (best for summaries)",
    "hybrid": "Combines local + global (best for most questions)",
    "naive":  "Plain vector search, no graph (baseline comparison)",
    "mix":    "Mixes all retrieval modes (most thorough, slowest)",
}


def make_rag():
    from lightrag import LightRAG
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

    async def embed_func(texts):
        import ollama as ol
        return [ol.embeddings(model=EMBED_MODEL, prompt=t)["embedding"] for t in texts]

    return LightRAG(
        working_dir=str(STORAGE_DIR),
        llm_model_func=llm_func,
        embedding_func=EmbeddingFunc(
            embedding_dim=768,
            max_token_size=8192,
            func=embed_func,
        ),
    )


async def query(rag, question: str, mode: str):
    from lightrag import QueryParam
    print(f"\n🔍 Query  : {question}")
    print(f"   Mode   : {mode}  — {QUERY_MODES.get(mode,'')}")
    print(f"   {'─'*50}")
    result = await rag.aquery(question, param=QueryParam(mode=mode))
    print(result)
    print()


async def interactive(rag):
    print("\n🧠 auto-linux Knowledge Graph — Interactive Query")
    print("   Type 'quit' to exit, 'modes' to list query modes.\n")
    mode = "hybrid"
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
            for m, desc in QUERY_MODES.items():
                print(f"  {m:<8} {desc}")
            continue
        if line.lower().startswith("mode "):
            new_mode = line.split()[1]
            if new_mode in QUERY_MODES:
                mode = new_mode
                print(f"  Switched to mode: {mode}")
            else:
                print(f"  Unknown mode. Options: {', '.join(QUERY_MODES)}")
            continue
        await query(rag, line, mode)


async def main():
    parser = argparse.ArgumentParser(description="Query the auto-linux knowledge graph")
    parser.add_argument("question", nargs="?", help="Question to ask (omit for interactive mode)")
    parser.add_argument("--mode", default="hybrid",
                        choices=list(QUERY_MODES.keys()),
                        help="Retrieval mode (default: hybrid)")
    args = parser.parse_args()

    if not STORAGE_DIR.exists():
        print(f"❌ Storage not found at {STORAGE_DIR}")
        print("   Run: bash build-graph.sh  first.")
        sys.exit(1)

    print("🔧 Loading knowledge graph...")
    rag = make_rag()

    if args.question:
        await query(rag, args.question, args.mode)
    else:
        await interactive(rag)


if __name__ == "__main__":
    asyncio.run(main())
