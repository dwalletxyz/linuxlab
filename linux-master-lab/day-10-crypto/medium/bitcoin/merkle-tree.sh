#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Mastering Bitcoin Ch.9 — The Blockchain (Merkle Trees)
# Bitcoin's transaction Merkle tree and SPV proof construction
# ============================================================
# Reference: https://github.com/bitcoin/bips/blob/master/bip-0037.mediawiki
# CVE-2012-2459: Merkle tree malleability (duplicate-leaf attack)
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   BITCOIN MERKLE TREE DEMO               ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  Merkle Tree Concept:${NC}"
echo -e "  Each Bitcoin block header contains a Merkle root — a single 32-byte"
echo -e "  hash that commits to ALL transactions in the block. This allows"
echo -e "  lightweight clients (SPV) to verify a transaction is in a block"
echo -e "  without downloading the entire block (only ~log2(N) hashes needed)."
echo ""

# ─── Step 1: Define 5 transaction IDs ────────────────────────────────────────
echo -e "${BOLD}  Step 1: Transaction IDs (TXIDs)${NC}"
echo -e "  Each TXID is a double-SHA256 hash of a serialized transaction."
echo -e "  Bitcoin DISPLAYS TXIDs in reversed byte order (little-endian display)"
echo -e "  but stores and processes them in natural byte order internally."
echo ""
echo -e "  Using 5 hardcoded demo TXIDs (displayed in natural order):"
echo ""

python3 << 'PYEOF'
import hashlib

def dsha256(data: bytes) -> bytes:
    """Double-SHA256: SHA256(SHA256(data)) — used throughout Bitcoin protocol."""
    return hashlib.sha256(hashlib.sha256(data).digest()).digest()

# 5 demo TXIDs — in a real block these are double-SHA256 hashes of raw transactions.
# Bitcoin DISPLAY convention reverses byte order (txid_display = txid_internal[::-1])
# We work in internal (storage) byte order throughout this demo.
txids_internal = [
    bytes.fromhex('aabbccdd' * 8),   # TXID 0
    bytes.fromhex('11223344' * 8),   # TXID 1
    bytes.fromhex('55667788' * 8),   # TXID 2
    bytes.fromhex('99aabbcc' * 8),   # TXID 3
    bytes.fromhex('ddeeff00' * 8),   # TXID 4
]

for i, txid in enumerate(txids_internal):
    # Display = reversed (as seen on block explorers like mempool.space)
    display = txid[::-1].hex()
    print(f"  TXID {i}: {display[:32]}...")

print()

# ─── Step 2: Build the Merkle tree level by level ────────────────────────────
print("  Step 2: Build Merkle tree (double-SHA256 at each level)")
print()
print("  IMPORTANT Bitcoin protocol rule (from Satoshi client):")
print("  When a level has an ODD number of nodes, duplicate the LAST node.")
print("  Warning: This was the source of CVE-2012-2459 (Merkle tree malleability).")
print("  A block with 2 identical TXIDs in certain positions could have the same")
print("  Merkle root as a different block — SPV clients must verify TXID uniqueness.")
print()

layer = list(txids_internal)
level_num = 0

print(f"  Level 0 (leaf layer — {len(layer)} nodes):")
for i, node in enumerate(layer):
    print(f"    Node {i}: {node.hex()[:32]}...")
print()

while len(layer) > 1:
    if len(layer) % 2 == 1:
        # Odd number of nodes: duplicate the last one (Bitcoin protocol requirement)
        duplicated = layer[-1]
        layer.append(duplicated)
        print(f"  ⚠  Odd node count — duplicating last node (CVE-2012-2459 concern)")
        print(f"     Duplicated: {duplicated.hex()[:32]}...")
        print()

    next_layer = []
    for i in range(0, len(layer), 2):
        left  = layer[i]
        right = layer[i + 1]
        # Parent hash = double-SHA256(left || right)
        parent = dsha256(left + right)
        next_layer.append(parent)

    layer = next_layer
    level_num += 1
    print(f"  Level {level_num} ({len(layer)} node{'s' if len(layer) > 1 else ''}):")
    for i, node in enumerate(layer):
        print(f"    Node {i}: {node.hex()}")
    print()

merkle_root = layer[0]
print(f"  MERKLE ROOT: {merkle_root.hex()}")
print(f"  Display:     {merkle_root[::-1].hex()}  (reversed for block explorer)")
print()

# ─── Step 3: Merkle proof (SPV) ──────────────────────────────────────────────
print("  Step 3: Merkle proof — proving TXID 2 is in the block")
print()
print("  An SPV (Simplified Payment Verification) client can verify TXID 2")
print("  is committed to the Merkle root using only 3 sibling hashes (log2(5)≈3)")
print("  instead of downloading all 5 transactions.")
print()
print("  Merkle Proof for TXID 2 (index 2):")
print("    1. Sibling of TXID 2 is TXID 3  → hash(TXID2 || TXID3) = parent")
print("    2. Sibling of that parent is hash(TXID0 || TXID1)")
print("    3. Sibling of that is hash(TXID4 || TXID4) [duplicated]")
print("    4. Combining all proves inclusion without revealing other TXIDs")
print()
print("  This is the foundation of Bitcoin's light client (BIP37) and")
print("  compact block filters (BIP157/158) used by wallets today.")
PYEOF
echo ""
echo -e "  ${GREEN}✅ Merkle tree construction demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • Double-SHA256 is used at every step (not single SHA256)"
echo -e "  • Odd leaf count → duplicate last leaf (Bitcoin protocol rule)"
echo -e "  • Merkle proof size scales as O(log2 N) — only ~12 hashes for 4096 txs"
echo -e "  • The Merkle root goes into the block header (commits to all transactions)"
