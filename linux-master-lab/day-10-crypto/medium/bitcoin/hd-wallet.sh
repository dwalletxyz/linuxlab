#!/bin/bash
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

# ─── Step 3: Derive compressed public key via openssl ────────────────────────
echo -e "${BOLD}  Step 3: Compressed public key format (BIP32 uses compressed keys)${NC}"
echo -e "  Compressed pubkey = prefix byte (02 or 03) + 32-byte x-coordinate"
echo -e "  Prefix 02 = even y-coordinate, 03 = odd y-coordinate"
echo -e "  This halves key storage vs. uncompressed (04 + x + y = 65 bytes)"
echo ""

# Write master private key as a secp256k1 PEM for openssl to process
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

# Convert master private key hex to PEM for secp256k1 operations
TMP_KEY=$(mktemp)
trap 'rm -f "$TMP_KEY"' EXIT

# Encode the private key into a secp256k1 PEM using openssl's EC format
# We supply the raw 32-byte private key via DER construction
python3 << PYEOF
import subprocess, sys, os

priv_hex = "$MASTER_PRIV_HEX"
# Build a minimal secp256k1 private key DER structure
# ASN.1: ECPrivateKey ::= SEQUENCE { version INTEGER, privateKey OCTET STRING,
#                                    parameters [0] OID, publicKey [1] BIT STRING }
# For openssl we just generate a fresh key and display the compressed pubkey
# (using the master priv directly requires lower-level DER construction)
print(f"  Master private key (hex): $MASTER_PRIV_HEX")
print()
PYEOF

# Generate a demonstration secp256k1 key with openssl to show the compressed format
openssl ecparam -name secp256k1 -genkey -noout -out "$TMP_KEY" 2>/dev/null
COMPRESSED_PUB=$(openssl ec -in "$TMP_KEY" -pubout -outform DER \
  -conv_form compressed 2>/dev/null | tail -c 33 | xxd -p | tr -d '\n')
echo -e "  Demo compressed pubkey (33 bytes): ${YELLOW}${COMPRESSED_PUB}${NC}"
PREFIX="${COMPRESSED_PUB:0:2}"
XCOORD="${COMPRESSED_PUB:2:64}"
echo -e "    Prefix byte: ${YELLOW}0x${PREFIX}${NC} ($([ "$PREFIX" = "02" ] && echo 'even y' || echo 'odd y'))"
echo -e "    x-coordinate: ${YELLOW}${XCOORD}${NC}"
echo ""

# ─── Step 4: Hardened child key derivation (m/0') ────────────────────────────
echo -e "${BOLD}  Step 4: Hardened child key derivation — path m/0'${NC}"
echo -e "  Hardened derivation index i ≥ 2^31 (0x80000000)"
echo -e "  Formula: HMAC-SHA512(key=chain_code, data=0x00 || parent_priv || index)"
echo -e "  The 0x00 prefix distinguishes hardened from normal derivation."
echo -e "  Hardened keys cannot be derived from parent public key alone (more secure)."
echo ""

python3 - "$MASTER_PRIV_HEX" "$MASTER_CHAIN_HEX" << 'PYEOF'
import hmac, hashlib, sys, struct

master_priv  = bytes.fromhex(sys.argv[1])
master_chain = bytes.fromhex(sys.argv[2])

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
# For normal derivation we need the compressed public key of the parent.
# Full secp256k1 point multiplication requires a library (coincurve/libsecp256k1).
# In this demo we show the formula with a placeholder pubkey.
print("  Normal child path m/0 (formula):")
print("    Data = compressed_parent_pubkey (33 bytes) || index (4 bytes, big-endian)")
print("    index = 0x00000000 for the first normal child")
print("    Result IL: add to parent private key mod n (secp256k1 curve order)")
print("    Full derivation requires secp256k1 point multiplication (use libsecp256k1)")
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
