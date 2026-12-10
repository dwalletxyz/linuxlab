#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Mastering Ethereum Appendix B — RLP Encoding
# Recursive Length Prefix: Ethereum's universal serialization format
# ============================================================
# References:
#   Yellow Paper Appendix B: https://ethereum.github.io/yellowpaper/paper.pdf
#   EIP-155 (replay protection): https://eips.ethereum.org/EIPS/eip-155
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   ETHEREUM RLP ENCODING DEMO             ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  RLP (Recursive Length Prefix) Overview:${NC}"
echo -e "  RLP is the ONLY encoding used throughout Ethereum for:"
echo -e "  transactions, blocks, state trie nodes, receipts, and p2p messages."
echo -e "  It is simpler than protobuf/MessagePack — only two types: strings and lists."
echo ""

echo -e "${BOLD}  RLP Encoding Rules (Appendix B, Ethereum Yellow Paper):${NC}"
echo -e "  Rule 1: Single byte 0x00–0x7f → encode as itself"
echo -e "  Rule 2: Short string (0–55 bytes) → 0x80+len, then data"
echo -e "  Rule 3: Long string (>55 bytes) → 0xb7+len_of_len, then len, then data"
echo -e "  Rule 4: Short list payload (≤55 bytes) → 0xc0+total_len, then encoded items"
echo -e "  Rule 5: Long list payload (>55 bytes) → 0xf7+len_of_len, then len, then items"
echo ""

python3 << 'PYEOF'
from Cryptodome.Hash import keccak

# ─── RLP primitive implementation ─────────────────────────────────────────────
def rlp_encode_item(data: bytes) -> bytes:
    """Encode a single byte string (RLP item) per Yellow Paper Appendix B."""
    if len(data) == 0:
        # Empty string → 0x80 (special case of Rule 2 with len=0)
        return bytes([0x80])
    elif len(data) == 1 and data[0] < 0x80:
        # Rule 1: single byte < 0x80 → encode as itself (no length prefix)
        return data
    elif len(data) <= 55:
        # Rule 2: short string → 0x80 + length prefix
        return bytes([0x80 + len(data)]) + data
    else:
        # Rule 3: long string → 0xb7 + bytes_needed_for_length, then length, then data
        lb = (len(data).bit_length() + 7) // 8   # bytes needed to represent the length
        return bytes([0xb7 + lb]) + len(data).to_bytes(lb, 'big') + data

def rlp_encode_list(items: list) -> bytes:
    """Encode a list of RLP items per Yellow Paper Appendix B."""
    # Encode each item first, then prefix the concatenated payload
    payload = b''.join(rlp_encode_item(i) for i in items)
    if len(payload) <= 55:
        # Rule 4: short list → 0xc0 + payload length
        return bytes([0xc0 + len(payload)]) + payload
    else:
        # Rule 5: long list → 0xf7 + bytes_for_length, then length, then payload
        lb = (len(payload).bit_length() + 7) // 8
        return bytes([0xf7 + lb]) + len(payload).to_bytes(lb, 'big') + payload

# ─── Helper: encode integer as minimal bytes (strip leading zeros) ─────────────
def int_to_bytes(n: int) -> bytes:
    """Convert integer to big-endian bytes, stripping leading zeros.
    Per RLP spec, integer 0 must be encoded as the empty string b'' (not b'\\x00')."""
    if n == 0:
        return b''   # IMPORTANT: nonce=0 → empty bytes, NOT 0x00
    return n.to_bytes((n.bit_length() + 7) // 8, 'big')

print("  Step 1: RLP encoding rules demonstration")
print()
# Single byte examples
print("  Rule 1 — single byte < 0x80:")
print(f"    rlp(0x01) = {rlp_encode_item(bytes([0x01])).hex()}")
print(f"    rlp(0x7f) = {rlp_encode_item(bytes([0x7f])).hex()}")
print()
print("  Rule 2 — empty string and short strings:")
print(f"    rlp(b'')     = {rlp_encode_item(b'').hex()}  (0x80 — empty string)")
print(f"    rlp('dog')   = {rlp_encode_item(b'dog').hex()}  (0x83 = 0x80+3, then 'dog')")
print(f"    rlp(0x80)    = {rlp_encode_item(bytes([0x80])).hex()}  (0x81 = short string of len 1)")
print()

# ─── Encode a simplified legacy Ethereum transaction ─────────────────────────
print("  Step 2: Encode a legacy Ethereum transaction (EIP-155, chainId=1)")
print()
print("  Legacy tx fields: [nonce, gasPrice, gasLimit, to, value, data]")
print("  EIP-155 adds: [chainId, 0, 0]  to prevent cross-chain replay attacks")
print()

# Transaction fields (all integers converted to minimal big-endian bytes)
nonce     = int_to_bytes(0)                        # nonce=0 → empty bytes (RLP rule)
gas_price = int_to_bytes(20 * 10**9)               # 20 Gwei = 20,000,000,000 wei
gas_limit = int_to_bytes(21000)                    # standard ETH transfer gas limit
to        = bytes.fromhex('d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c')  # 20-byte address
value     = int_to_bytes(10**18)                   # 1 ETH in wei = 10^18
data      = b''                                    # empty data for simple ETH transfer
chain_id  = int_to_bytes(1)                        # chainId=1 (Ethereum mainnet, EIP-155)

print(f"  nonce:     {nonce.hex() if nonce else '(empty)':<20} → int 0")
print(f"  gasPrice:  {gas_price.hex():<20} → {int.from_bytes(gas_price,'big'):,} wei (20 Gwei)")
print(f"  gasLimit:  {gas_limit.hex():<20} → {int.from_bytes(gas_limit,'big'):,}")
print(f"  to:        {to.hex():<20}")
print(f"  value:     {value.hex():<20}")
print(f"  data:      (empty)")
print(f"  chainId:   {chain_id.hex():<20} → 1 (mainnet, EIP-155)")
print(f"  r, s:      (empty) ← EIP-155 uses 0,0 as placeholders before signing")
print()

# EIP-155: append [chainId, 0, 0] BEFORE signing to include chain in hash
tx_items = [nonce, gas_price, gas_limit, to, value, data, chain_id, b'', b'']
encoded = rlp_encode_list(tx_items)

print(f"  RLP encoded transaction ({len(encoded)} bytes):")
print(f"  {encoded.hex()}")
print()

# Explain the first byte
first_byte = encoded[0]
if first_byte >= 0xf8:
    print(f"  First byte 0x{first_byte:02x}: long list prefix (>55 bytes payload)")
elif first_byte >= 0xc0:
    payload_len = first_byte - 0xc0
    print(f"  First byte 0x{first_byte:02x}: short list prefix → payload length = {payload_len} bytes")
print()

# ─── keccak256 signing hash ───────────────────────────────────────────────────
print("  Step 3: Transaction signing hash = keccak256(rlp_encoded_tx)")
print("  The private key signs this hash → produces r, s, v signature values")
print()

k = keccak.new(digest_bits=256)
k.update(encoded)
signing_hash = k.hexdigest()
print(f"  keccak256(RLP tx): {signing_hash}")
print()
print("  After signing: v = chainId×2 + 35 + recovery_id  (EIP-155 formula)")
print("  v=37 means mainnet (chainId=1) with recovery_id=0")
print("  v=38 means mainnet (chainId=1) with recovery_id=1")
print("  Pre-EIP-155 legacy: v=27 or v=28 (no chain protection)")
PYEOF
echo ""
echo -e "  ${GREEN}✅ RLP encoding demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • RLP has only two types: byte strings and lists — no integers, floats, or maps"
echo -e "  • Integer 0 encodes as the empty string (0x80) — NOT as 0x00"
echo -e "  • EIP-155 appends [chainId, 0, 0] to the tx before hashing to sign"
echo -e "  • The tx signing hash is keccak256 of the RLP-encoded field list"
