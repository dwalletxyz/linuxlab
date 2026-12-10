#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Mastering Bitcoin Ch.5 — HD Wallets (BIP-32/BIP-44)
# Hierarchical Deterministic Wallet Key Derivation
# ============================================================
# BIP32: https://github.com/bitcoin/bips/blob/master/bip-0032.mediawiki
# BIP44: https://github.com/bitcoin/bips/blob/master/bip-0044.mediawiki
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   BIP32 HD WALLET KEY DERIVATION DEMO    ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  HD Wallet Concept:${NC}"
echo -e "  One master seed generates an entire tree of key pairs."
echo -e "  Each parent key can derive unlimited child keys deterministically."
echo -e "  Formula: HMAC-SHA512(key=chaincode, data=pubkey||index)"
echo ""

# ─── Step 1: Use the BIP39 official test vector seed ─────────────────────────
echo -e "${BOLD}  Step 1: Master seed (BIP39 test vector)${NC}"
echo -e "  Using 'abandon × 11 + about' mnemonic → 64-byte PBKDF2 seed"
echo -e "  This is the official BIP32 test vector for verification."
echo ""

# BIP39 "abandon × 11 + about" test vector seed (64 bytes = 128 hex chars)
# Computed by: PBKDF2-HMAC-SHA512(mnemonic, "mnemonic", 2048 iterations)
SEED_HEX="5eb00bbddcf069084889a8ab9155568165f5c453ccb85e70811aaed6f6da5fc19a5ba02b7866f33c0e95a66de9fab51d94a7f78c7e9e0384cfcc5c94e4568a8d7b"
echo -e "  Seed (64 bytes): ${YELLOW}${SEED_HEX:0:64}${NC}"
echo -e "                   ${YELLOW}${SEED_HEX:64}${NC}"
echo ""

# ─── Step 2: Derive master private key + chain code ──────────────────────────
echo -e "${BOLD}  Step 2: HMAC-SHA512(key='Bitcoin seed', data=seed) → master key${NC}"
echo -e "  The literal string 'Bitcoin seed' is the HMAC key — defined by BIP32."
echo -e "  Output (512 bits): left 32 bytes = master private key,"
echo -e "                     right 32 bytes = master chain code"
echo ""

python3 - "$SEED_HEX" << 'PYEOF'
import hmac, hashlib, sys, struct

seed = bytes.fromhex(sys.argv[1])

# BIP32 Master Key Generation
# I = HMAC-SHA512(Key = "Bitcoin seed", Data = seed)
I = hmac.new(b'Bitcoin seed', seed, hashlib.sha512).digest()
master_priv  = I[:32]    # left half = master private key (k)
master_chain = I[32:]    # right half = master chain code (c)

print(f"  Master private key  (IL, 32 bytes): {master_priv.hex()}")
print(f"  Master chain code   (IR, 32 bytes): {master_chain.hex()}")
print()

# Validate: private key must be in range [1, curve_order-1]
# secp256k1 curve order n = FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
n = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
priv_int = int.from_bytes(master_priv, 'big')
if 1 <= priv_int < n:
    print("  ✅ Master private key is in valid secp256k1 range")
else:
    print("  ❌ Master private key out of range — regenerate seed")
print()
PYEOF
echo ""

# ─── Step 3: Compressed public key of the master key (real point multiplication) ──
echo -e "${BOLD}  Step 3: Compressed public key of the master key (secp256k1)${NC}"
echo -e "  Compressed pubkey = prefix byte (02 or 03) + 32-byte x-coordinate"
echo -e "  Prefix 02 = even y-coordinate, 03 = odd y-coordinate"
echo -e "  Computed by scalar multiplication: PUB = priv * G on secp256k1"
echo -e "  (pycryptodome has no secp256k1 curve, so this is pure Python below)"
echo ""

MASTER_PRIV_HEX=$(python3 - "$SEED_HEX" << 'PYEOF'
import hmac, hashlib, sys
seed = bytes.fromhex(sys.argv[1])
I = hmac.new(b'Bitcoin seed', seed, hashlib.sha512).digest()
print(I[:32].hex())
PYEOF
)

MASTER_CHAIN_HEX=$(python3 - "$SEED_HEX" << 'PYEOF'
import hmac, hashlib, sys
seed = bytes.fromhex(sys.argv[1])
I = hmac.new(b'Bitcoin seed', seed, hashlib.sha512).digest()
print(I[32:].hex())
PYEOF
)

COMPRESSED_PUB=$(python3 - "$MASTER_PRIV_HEX" << 'PYEOF'
import sys

# secp256k1 domain parameters
P  = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F
N  = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
Gx = 0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798
Gy = 0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8

priv = int(sys.argv[1], 16)

def point_add(P1, P2):
    if P1 is None: return P2
    if P2 is None: return P1
    (x1, y1), (x2, y2) = P1, P2
    if x1 == x2 and (y1 + y2) % P == 0: return None
    if P1 == P2:
        lam = (3 * x1 * x1) * pow(2 * y1, -1, P) % P
    else:
        lam = (y2 - y1) * pow(x2 - x1, -1, P) % P
    x3 = (lam * lam - x1 - x2) % P
    return (x3, (lam * (x1 - x3) - y1) % P)

def scalar_mult(k, point):
    result = None
    addend = point
    while k:
        if k & 1:
            result = point_add(result, addend)
        addend = point_add(addend, addend)
        k >>= 1
    return result

assert 1 <= priv < N, "private key out of range"
x, y = scalar_mult(priv, (Gx, Gy))
prefix = 0x02 if y % 2 == 0 else 0x03
pub = bytes([prefix]) + x.to_bytes(32, 'big')
print(pub.hex())
PYEOF
)
echo -e "  Master private key (32 bytes): ${YELLOW}${MASTER_PRIV_HEX}${NC}"
echo -e "  Compressed pubkey (33 bytes): ${YELLOW}${COMPRESSED_PUB}${NC}"
PREFIX="${COMPRESSED_PUB:0:2}"
XCOORD="${COMPRESSED_PUB:2:64}"
echo -e "    Prefix byte: ${YELLOW}0x${PREFIX}${NC} ($([ "$PREFIX" = "02" ] && echo 'even y' || echo 'odd y'))"
echo -e "    x-coordinate: ${YELLOW}${XCOORD}${NC}"
echo ""

# hash160 of the compressed pubkey = BIP32 master key fingerprint (first 4 bytes)
FINGERPRINT=$(python3 - "$COMPRESSED_PUB" << 'PYEOF'
import hashlib, sys
pub = bytes.fromhex(sys.argv[1])
h160 = hashlib.new('ripemd160', hashlib.sha256(pub).digest()).digest()
print(h160.hex())
PYEOF
)
echo -e "  hash160(compressed pubkey): ${YELLOW}${FINGERPRINT}${NC}"
echo -e "    first 4 bytes = BIP32 extended-key fingerprint: ${YELLOW}${FINGERPRINT:0:8}${NC}"
echo ""

# ─── Step 4: Hardened child key derivation (m/0') ────────────────────────────
echo -e "${BOLD}  Step 4: Hardened child key derivation — path m/0'${NC}"
echo -e "  Hardened derivation index i ≥ 2^31 (0x80000000)"
echo -e "  Formula: HMAC-SHA512(key=chain_code, data=0x00 || parent_priv || index)"
echo -e "  The 0x00 prefix distinguishes hardened from normal derivation."
echo -e "  Hardened keys cannot be derived from parent public key alone (more secure)."
echo ""

python3 - "$MASTER_PRIV_HEX" "$MASTER_CHAIN_HEX" "$COMPRESSED_PUB" << 'PYEOF'
import hmac, hashlib, sys, struct

master_priv  = bytes.fromhex(sys.argv[1])
master_chain = bytes.fromhex(sys.argv[2])
compressed_pub = bytes.fromhex(sys.argv[3])

# Hardened child m/0': index = 0 + 2^31 = 0x80000000
index_h = struct.pack('>I', 0x80000000)   # big-endian uint32, hardened
# Data = 0x00 (padding byte) || parent_private_key || index
data_hardened = bytes([0x00]) + master_priv + index_h

I_child = hmac.new(master_chain, data_hardened, hashlib.sha512).digest()
child_priv  = I_child[:32]
child_chain = I_child[32:]

print(f"  Hardened child path m/0':")
print(f"    Child private key  : {child_priv.hex()}")
print(f"    Child chain code   : {child_chain.hex()}")
print()

# Normal child m/0: HMAC-SHA512(key=chain_code, data=compressed_pubkey || index)
# We now have the REAL compressed parent pubkey, so we can derive the real child.
index_n = struct.pack('>I', 0)   # first normal child
data_normal = compressed_pub + index_n
I_n = hmac.new(master_chain, data_normal, hashlib.sha512).digest()
normal_priv_bytes = I_n[:32]
normal_chain = I_n[32:]

# child_priv = (parent_priv + IL) mod n
N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
parent_int = int.from_bytes(master_priv, 'big')
il_int = int.from_bytes(normal_priv_bytes, 'big')
child_key = ((parent_int + il_int) % N).to_bytes(32, 'big')

print("  Normal child path m/0 (real derivation):")
print(f"    Data = compressed_parent_pubkey (33 bytes) || index 0x00000000")
print(f"    Normal child private key: {child_key.hex()}")
print(f"    Normal child chain code : {normal_chain.hex()}")
print(f"    Note: normal children CAN be derived from the parent's pubkey alone")
print(f"    (that's why the parent pubkey is safe to share — but never the chain code)")
print()
PYEOF
echo ""

# ─── Step 5: BIP44 path explanation ──────────────────────────────────────────
echo -e "${BOLD}  Step 5: BIP44 derivation path m/44'/0'/0'/0/0${NC}"
echo -e "  BIP44 defines a standard path for deterministic accounts:"
echo ""
echo -e "  ${YELLOW}m / purpose' / coin_type' / account' / change / address_index${NC}"
echo ""
echo -e "  m          = master key"
echo -e "  44'        = purpose (BIP44), hardened"
echo -e "  0'         = coin type: 0 = Bitcoin mainnet, hardened"
echo -e "  0'         = account 0, hardened"
echo -e "  0          = external chain (0=receive addresses, 1=change)"
echo -e "  0          = first address (index 0)"
echo ""
echo -e "  ${CYAN}This path generates your wallet's first receive address.${NC}"
echo -e "  Wallets like Electrum and Ledger use this path to restore from seed."
echo ""
echo -e "  ${GREEN}✅ HD wallet derivation demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • HMAC-SHA512 with 'Bitcoin seed' as the key bootstraps the master key"
echo -e "  • Hardened keys protect the parent: compromising a child doesn't leak parent"
echo -e "  • Chain code is the 'tweak factor' that makes derivation one-way"
echo -e "  • BIP44 paths are the standard across wallets (Ledger, Trezor, MetaMask)"
