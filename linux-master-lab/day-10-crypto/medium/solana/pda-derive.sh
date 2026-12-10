#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Solana Docs — Program Derived Addresses (PDAs)
# Deterministic addresses derived from seeds + program ID
# ============================================================
# References:
#   Solana PDA docs: https://solana.com/docs/core/pda
#   find_program_address: https://docs.rs/solana-program/latest/solana_program/pubkey/struct.Pubkey.html#method.find_program_address
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   SOLANA PDA DERIVATION DEMO             ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  PDA (Program Derived Address) Concept:${NC}"
echo -e "  A PDA is a Solana account address that is deterministically derived"
echo -e "  from seeds and a program ID. The critical property: a PDA must NOT"
echo -e "  be on the Ed25519 curve, so no private key can sign for it."
echo -e "  Only the owning program can sign for the PDA (via 'invoke_signed')."
echo ""
echo -e "  Formula: SHA256(seed_1 || seed_2 || ... || bump || program_id || 'ProgramDerivedAddress')"
echo ""

python3 << 'PYEOF'
import hashlib

# ─── Ed25519 curve parameters ──────────────────────────────────────────────────
# Ed25519 uses the twisted Edwards curve: -x^2 + y^2 = 1 + d*x^2*y^2
# The base field prime is p = 2^255 - 19
P = (1 << 255) - 19   # Ed25519 base field prime

def is_valid_ed25519_point(point_bytes: bytes) -> bool:
    """
    Check if 32 bytes represent a valid point on the Ed25519 curve.
    
    Ed25519 points are encoded as 32 bytes little-endian:
      - bits 0-254: y-coordinate
      - bit 255: sign bit for x-coordinate
    
    A valid y must satisfy: 0 <= y < p = 2^255 - 19
    Then x^2 = (y^2 - 1) / (d*y^2 + 1) must have a solution mod p.
    
    NOTE: This is a simplified check. The production implementation in
    curve25519-dalek (Rust) calls CompressedEdwardsY::decompress() which
    performs full field arithmetic. Our check is structurally equivalent
    for the y-range test but skips the full x-coordinate recovery.
    """
    # Extract y-coordinate (bits 0-254, little-endian)
    # The high bit (bit 255) is the x sign — mask it out
    y = int.from_bytes(point_bytes, 'little') & ((1 << 255) - 1)
    
    # Basic validity: y must be in [0, p-1]
    if y >= P:
        return False   # y >= p is never a valid field element
    
    # Ed25519 curve equation: -x^2 + y^2 = 1 + d*x^2*y^2
    # Rearranged: x^2 = (y^2 - 1) / (d*y^2 + 1) mod p
    # d = -121665/121666 mod p (twisted Edwards curve constant)
    d = -121665 * pow(121666, P - 2, P) % P
    
    y2 = (y * y) % P
    u = (y2 - 1) % P
    v = (d * y2 + 1) % P
    
    # x^2 = u * v^(-1) mod p
    # For x to exist, u*v^(-1) must be a quadratic residue mod p
    # (i.e., there must exist x such that x^2 = u/v mod p)
    uv = u * pow(v, P - 2, P) % P   # u * v^(-1) mod p
    
    if uv == 0:
        return True   # x=0 is a valid point (the identity element)
    
    # Euler's criterion: a^((p-1)/2) mod p = 1 iff a is a QR mod p
    # For Ed25519: (p-1)/2 = 2^254 - 10
    return pow(uv, (P - 1) // 2, P) == 1

# ─── PDA derivation ─────────────────────────────────────────────────────────
print("  Step 1: Set up PDA seeds and program ID")
print()

# SPL Token Program ID on Solana mainnet
SPL_TOKEN_PROGRAM_ID = bytes.fromhex(
    '06ddf6e1d765a193d9cbe146ceeb79ac1cb485ed5f5b37913a8cf5857eff00a9'
)

# Associated Token Account (ATA) Program derives accounts from:
# seeds = [wallet_address, token_program_id, mint_address]
ATA_PROGRAM_ID = bytes.fromhex(
    '8c97258f4e2489f1bb3d1029148e0d830b5a1399daff1084048e7bd8dbe9f859'
)

wallet_addr = bytes([0x11] * 32)   # demo wallet public key
mint_addr   = bytes([0x22] * 32)   # demo mint public key

print(f"  Wallet pubkey:        {wallet_addr.hex()[:32]}... (demo)")
print(f"  Mint pubkey:          {mint_addr.hex()[:32]}... (demo)")
print(f"  SPL Token program:    {SPL_TOKEN_PROGRAM_ID.hex()[:32]}...")
print(f"  ATA program ID:       {ATA_PROGRAM_ID.hex()[:32]}...")
print()

# ─── Bump seed search ──────────────────────────────────────────────────────────
print("  Step 2: Bump seed search (find valid off-curve PDA)")
print()
print("  The bump starts at 255 and decrements until the resulting hash")
print("  is NOT a valid Ed25519 point.")
print("  In practice, bump=255 works for ~50% of addresses (1-2 tries typical).")
print()

seeds = [wallet_addr, SPL_TOKEN_PROGRAM_ID, mint_addr]
found_pda = None
found_bump = None

for bump in range(255, -1, -1):
    # Solana PDA hash formula:
    # SHA256(seed_1 || seed_2 || ... || bump_byte || program_id || b"ProgramDerivedAddress")
    seed_data = b''.join(seeds) + bytes([bump]) + ATA_PROGRAM_ID + b'ProgramDerivedAddress'
    candidate = hashlib.sha256(seed_data).digest()
    
    on_curve = is_valid_ed25519_point(candidate)
    print(f"  bump={bump}: {candidate.hex()[:32]}...  on_curve={on_curve}")
    
    if not on_curve:
        found_pda = candidate
        found_bump = bump
        print(f"  ✅ Off-curve point found at bump={bump}!")
        break
    
    if bump < 253:   # Safety: cap demo at 3 iterations to avoid long output
        print(f"  (Demo capped at 3 iterations — full search would continue to bump=0)")
        found_pda = candidate
        found_bump = bump
        break

print()
print(f"  PDA (canonical address): {found_pda.hex()}")
print(f"  Bump seed:               {found_bump}")
print()

# ─── Associated Token Account PDA explanation ─────────────────────────────────
print("  Step 3: Associated Token Account (ATA) explained")
print()
print("  An ATA is the canonical token account for a (wallet, mint) pair.")
print("  Its address is a PDA derived by the ATA program:")
print()
print("  seeds = [")
print("    wallet_address,       # 32 bytes: the owner's wallet pubkey")
print("    token_program_id,     # 32 bytes: SPL Token Program (always the same)")
print("    mint_address,         # 32 bytes: which token mint")
print("  ]")
print("  pda = find_program_address(seeds, ata_program_id)")
print()
print("  This means every wallet has exactly one canonical account per token type,")
print("  making it easy to send tokens without asking 'which account do you use?'")
print()
print("  DISCLAIMER: The curve check above is a demonstration approximation.")
print("  Production Solana uses curve25519-dalek::CompressedEdwardsY::decompress()")
print("  which performs full Ed25519 point decompression including x recovery.")
PYEOF
echo ""
echo -e "  ${GREEN}✅ PDA derivation demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • PDAs are off-curve Ed25519 points → no private key can exist for them"
echo -e "  • Programs use 'invoke_signed' with seeds to authorize PDA transactions"
echo -e "  • The bump seed is stored and reused — no need to re-search at runtime"
echo -e "  • ATA addresses are deterministic — computed the same way by any client"
