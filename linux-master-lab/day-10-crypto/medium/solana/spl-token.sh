#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Solana Docs — SPL Token Program
# Mint account layout and token account structure
# ============================================================
# References:
#   SPL Token Program: https://spl.solana.com/token
#   Mint layout source: https://github.com/solana-labs/solana-program-library/blob/master/token/program/src/state.rs
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   SOLANA SPL TOKEN PROGRAM DEMO          ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  SPL Token Account Types:${NC}"
echo -e "  Solana has THREE kinds of accounts in the token ecosystem:"
echo -e "    1. Mint account  — describes the token (supply, decimals, authority)"
echo -e "    2. Token account — holds tokens for one owner (balance + ownership)"
echo -e "    3. Wallet account — the user's SOL-holding system account"
echo ""
echo -e "  The Mint account is 82 bytes (Borsh serialized)."
echo ""

# ─── Step 1: Generate a mint authority keypair ───────────────────────────────
echo -e "${BOLD}  Step 1: Generate mint authority keypair (ed25519)${NC}"
openssl genpkey -algorithm ed25519 -out "$DIR/mint-authority.pem" 2>/dev/null
MINT_AUTH_PUB=$(openssl pkey -in "$DIR/mint-authority.pem" -pubout -outform DER 2>/dev/null \
  | tail -c 32 | xxd -p | tr -d '\n')
echo -e "  Mint authority pubkey: ${YELLOW}${MINT_AUTH_PUB}${NC}"
echo ""

# ─── Step 2: Explain and construct the Mint account layout ───────────────────
echo -e "${BOLD}  Step 2: SPL Token Mint account layout (82 bytes)${NC}"
echo ""

python3 - "$MINT_AUTH_PUB" << 'PYEOF'
import struct, sys

mint_auth_hex = sys.argv[1]
mint_auth = bytes.fromhex(mint_auth_hex)

# ─── COption<Pubkey> in Borsh ──────────────────────────────────────────────────
# Rust's Option<T> serialized with Borsh:
#   None = 4 bytes of zeros (0x00000000)
#   Some(v) = 4 bytes 0x01000000 (little-endian u32 = 1) + serialized T
#
# COption is Solana's C-compatible Option used in token accounts.
# DIFFERENT from Rust's Option in some serializers — COption always uses 4-byte discriminant.

SOME = 1
NONE = 0

print("  Mint account field layout (Borsh serialization):")
print()
print("  Offset  Bytes  Field                   Description")
print("  ------  -----  -----                   -----------")
print("  0       4      mint_authority tag       0x01000000 = Some, 0x00000000 = None")
print("  4       32     mint_authority pubkey    ed25519 public key (or zeros if None)")
print("  36      8      supply                  u64 little-endian (total tokens minted)")
print("  44      1      decimals                u8 (token divisibility, e.g. 6 = USDC)")
print("  45      1      is_initialized          bool (1 = initialized, 0 = uninitialized)")
print("  46      4      freeze_authority tag    COption discriminant")
print("  50      32     freeze_authority pubkey ed25519 public key (or zeros if None)")
print("  Total:  82 bytes")
print()

# ─── Build the binary Mint account layout ─────────────────────────────────────
# mint_authority: Some(mint_auth pubkey)
mint_authority_field = struct.pack('<I', SOME) + mint_auth    # 4 + 32 = 36 bytes

# supply: 1,000,000 tokens with 6 decimals = 1,000,000 × 10^6 = 1 × 10^12 raw units
supply = 1_000_000_000_000   # 1 million tokens (decimals=6)
supply_packed = struct.pack('<Q', supply)                      # u64 little-endian = 8 bytes

# decimals: 6 (like USDC — 1 token = 10^6 raw units)
decimals = bytes([6])                                          # 1 byte

# is_initialized: True
initialized = bytes([1])                                       # 1 byte (bool)

# freeze_authority: None (no freeze authority — most token mints)
freeze_auth_field = struct.pack('<I', NONE) + bytes(32)        # 4 + 32 = 36 bytes

# Assemble the full 82-byte Mint account
mint_layout = (
    mint_authority_field +   # 36 bytes
    supply_packed +          # 8 bytes
    decimals +               # 1 byte
    initialized +            # 1 byte
    freeze_auth_field        # 36 bytes
)                            # = 82 bytes total

assert len(mint_layout) == 82, f"Expected 82 bytes, got {len(mint_layout)}"
print(f"  Binary Mint account layout ({len(mint_layout)} bytes = 164 hex chars):")
print(f"  {mint_layout.hex()}")
print()

# ─── Annotated hex breakdown ───────────────────────────────────────────────────
print("  Annotated breakdown:")
print(f"    [0:4]   {mint_layout[0:4].hex():<8}    mint_authority tag = {struct.unpack('<I', mint_layout[0:4])[0]} (Some)")
print(f"    [4:36]  {mint_layout[4:36].hex()[:32]}... mint_authority pubkey")
print(f"    [36:44] {mint_layout[36:44].hex():<16}  supply = {struct.unpack('<Q', mint_layout[36:44])[0]:,}")
print(f"    [44]    {mint_layout[44:45].hex():<4}              decimals = {mint_layout[44]}")
print(f"    [45]    {mint_layout[45:46].hex():<4}              is_initialized = {bool(mint_layout[45])}")
print(f"    [46:50] {mint_layout[46:50].hex():<8}    freeze_authority tag = {struct.unpack('<I', mint_layout[46:50])[0]} (None)")
print(f"    [50:82] {mint_layout[50:82].hex()[:32]}... freeze_authority pubkey (zeros = None)")
print()

# ─── Step 3: Deserialize (simulate reading from account data) ─────────────────
print("  Step 3: Deserialize Mint account data (simulate account read)")
print()

raw = mint_layout   # in reality: account.data from RPC

auth_tag, = struct.unpack_from('<I', raw, 0)
auth_key = raw[4:36].hex()
supply_val, = struct.unpack_from('<Q', raw, 36)
dec_val = raw[44]
init_val = bool(raw[45])
freeze_tag, = struct.unpack_from('<I', raw, 46)
freeze_key = raw[50:82].hex()

print(f"  Deserialized fields:")
print(f"    mint_authority:     {'Some(' + auth_key[:16] + '...)' if auth_tag == 1 else 'None'}")
print(f"    supply:             {supply_val:,} raw units")
print(f"    supply (formatted): {supply_val / 10**dec_val:,.2f} tokens")
print(f"    decimals:           {dec_val}")
print(f"    is_initialized:     {init_val}")
print(f"    freeze_authority:   {'None' if freeze_tag == 0 else 'Some(' + freeze_key[:16] + '...)'}")
PYEOF
echo ""
echo -e "  ${GREEN}✅ SPL Token mint account demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • Mint accounts are 82 bytes — fixed size (no dynamic fields)"
echo -e "  • COption uses a 4-byte Borsh discriminant (u32), not a 1-byte tag"
echo -e "  • supply is in raw units; divide by 10^decimals for human-readable amount"
echo -e "  • is_initialized must be true before the mint can be used"
echo -e "  • Token accounts (not shown) hold per-wallet balances and are 165 bytes"
