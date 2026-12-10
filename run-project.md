# How to Run the Linux Master Lab

---

cd /home/hakara/Documents/auto-linux/linux-master-lab/web-viewer
bash start.sh


## 🧠 Knowledge Graph (LightRAG)

Explore the entire project as an AI-queryable knowledge graph.

```bash
cd /home/hakara/Documents/auto-linux/knowledge-graph

# Step 1 — install Ollama + LightRAG (once)
bash setup-lightrag.sh

# Step 2 — build the graph from all project files (10–30 min)
bash build-graph.sh

# Step 3 — visual WebUI  →  http://localhost:9621
bash start-webui.sh

# Or query from the terminal
bash query-graph.sh "What Linux commands are covered in day 3?"
bash query-graph.sh "How does Bitcoin address generation work?" --mode global
bash query-graph.sh   # interactive mode
```

See [`knowledge-graph/README.md`](knowledge-graph/README.md) for full documentation.

---

## Normal entry point (full lab menu)

```bash
cd /home/hakara/Documents/auto-linux/linux-master-lab
bash lab.sh
```

Then press **10** to enter the Day 10 Cryptography & Blockchain sub-menu.

---

## Day 10 — direct entry (skip the main menu)

```bash
cd /home/hakara/Documents/auto-linux/linux-master-lab/day-10-crypto
bash menu.sh
```

The sub-menu gives you access to every script in the module:

```
1) Notes & Reference
2) Hashing Demos
3) Key Generation & Signing
4) Blockchain  → Bitcoin / Ethereum / Solana (each has its own sub-menu)
5) Exercise    (10 graded tasks, saves score to progress.json)
6) Challenges  (3 CTF-style challenges)
7) Tools       (hash identifier, encode/decode toolkit)
```

---

## Run any single script directly

```bash
# ── Exercise (10 graded tasks) ──────────────────────────────
bash day-10-crypto/exercise.sh

# ── Hashes ─────────────────────────────────────────────────
bash day-10-crypto/hashes/hash-demo.sh
bash day-10-crypto/hashes/rainbow-table-demo.sh

# ── Keys ───────────────────────────────────────────────────
bash day-10-crypto/keys/generate-rsa.sh
bash day-10-crypto/keys/generate-ec.sh          # secp256k1 — Bitcoin/Ethereum
bash day-10-crypto/keys/generate-ed25519.sh     # Ed25519   — Solana
bash day-10-crypto/keys/sign-verify.sh          # all 3 curves side-by-side

# ── Bitcoin ────────────────────────────────────────────────
bash day-10-crypto/blockchain/bitcoin/btc-address.sh
bash day-10-crypto/blockchain/bitcoin/btc-tx-sign.sh

# ── Ethereum ───────────────────────────────────────────────
bash day-10-crypto/blockchain/ethereum/eth-address.sh
bash day-10-crypto/blockchain/ethereum/eth-sign.sh

# ── Solana ─────────────────────────────────────────────────
bash day-10-crypto/blockchain/solana/sol-keygen.sh
bash day-10-crypto/blockchain/solana/sol-sign.sh

# ── Challenges ─────────────────────────────────────────────
bash day-10-crypto/challenges/challenge-01-hash-crack.sh
bash day-10-crypto/challenges/challenge-02-decode.sh
bash day-10-crypto/challenges/challenge-03-blockchain.sh

# ── Tools ──────────────────────────────────────────────────
bash day-10-crypto/tools/hash-identifier.sh <hash_or_address>
bash day-10-crypto/tools/encode-decode.sh        # interactive menu
```

---

## Read the notes (no terminal needed)

```bash
# Use glow for beautiful rendered markdown (installed)
glow day-10-crypto/notes/crypto-basics.md
glow day-10-crypto/notes/bitcoin-crypto.md
glow day-10-crypto/notes/ethereum-crypto.md
glow day-10-crypto/notes/solana-crypto.md
glow day-10-crypto/tools/crypto-cheatsheet.md
glow day-10-crypto/blockchain/bitcoin/btc-features.md
glow day-10-crypto/blockchain/ethereum/eth-features.md
glow day-10-crypto/blockchain/solana/sol-features.md

# Or plain less
less day-10-crypto/notes/crypto-basics.md
```

## View translations in the BROWSER (recommended for Khmer/CJK)

```bash
cd /home/hakara/Documents/auto-linux/linux-master-lab/web-viewer
bash start.sh
```

Browser opens automatically to http://localhost:8765
Press Ctrl+C in the terminal to stop the server.

Direct URLs:
- http://localhost:8765           ← home (all languages)
- http://localhost:8765/km        ← Khmer documents
- http://localhost:8765/km/crypto-basics
- http://localhost:8765/km/btc-features
- http://localhost:8765/id        ← Indonesian
- http://localhost:8765/ja        ← Japanese
- http://localhost:8765/ko        ← Korean
- http://localhost:8765/zh        ← Chinese
- http://localhost:8765/fr        ← French

---

## View translations in terminal (fallback)

```bash
# Interactive language + document picker
bash translate.sh

# Jump straight to a language
bash translate.sh km    # Khmer
bash translate.sh id    # Bahasa Indonesia
bash translate.sh ja    # Japanese
bash translate.sh ko    # Korean
bash translate.sh zh    # Chinese
bash translate.sh fr    # French

# Open one specific document directly
bash translate.sh km crypto-basics
bash translate.sh zh btc-features
bash translate.sh fr cheatsheet
```

---

## Optional dependencies (for full functionality)

```bash
# keccak-256 hashing (Ethereum address demo)
pip3 install pycryptodome

# Base58 encoding (Bitcoin/Solana address display)
pip3 install base58

# Full Ethereum toolkit
pip3 install web3 eth-utils

# bcrypt demo in rainbow-table script
pip3 install bcrypt

# Solana CLI (keygen, pubkey, grind)
# https://docs.solana.com/cli/install-solana-cli-tools
```

Without these the scripts still run — they fall back gracefully and show the
raw hex where the encoded address would appear.
