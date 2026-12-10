#!/bin/bash
# ============================================================
# Mastering Ethereum Ch.5 — Keys, Addresses
# Ethereum keystore file (EIP-55 checksum address + JSON structure)
# ============================================================
# References:
#   EIP-55:  https://eips.ethereum.org/EIPS/eip-55
#   Web3 Secret Storage: https://github.com/ethereum/wiki/wiki/Web3-Secret-Storage-Definition
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   ETHEREUM KEYSTORE DEMO                 ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  Ethereum Address Derivation:${NC}"
echo -e "  1. Generate secp256k1 private key"
echo -e "  2. Derive 64-byte uncompressed public key"
echo -e "  3. keccak256(pubkey_bytes) → last 20 bytes = raw address"
echo -e "  4. EIP-55 mixed-case checksum"
echo -e "  5. Package into keystore JSON (EIP-55 / web3 secret storage format)"
echo ""

# ─── Step 1: Generate secp256k1 private key ──────────────────────────────────
echo -e "${BOLD}  Step 1: Generate secp256k1 private key${NC}"
openssl ecparam -name secp256k1 -genkey -noout \
  -out "$DIR/eth-key.pem" 2>/dev/null

PRIV_HEX=$(openssl ec -in "$DIR/eth-key.pem" -text -noout 2>/dev/null \
  | grep -A 10 "priv:" | grep -v "priv:" | tr -d ' \n:' | head -c 64)
echo -e "  Private key (32 bytes): ${YELLOW}${PRIV_HEX}${NC}"
echo ""

# ─── Step 2: Derive 64-byte uncompressed public key ──────────────────────────
echo -e "${BOLD}  Step 2: Derive uncompressed public key (drop 04 prefix)${NC}"
echo -e "  Ethereum always uses UNCOMPRESSED keys for address derivation."
echo -e "  Uncompressed = 0x04 prefix + 32-byte x + 32-byte y = 65 bytes total"
echo -e "  We drop the 0x04 prefix → 64 bytes of raw (x, y) coordinates."
echo ""

# Extract the 64-byte uncompressed pubkey (last 128 hex chars of uncompressed DER)
PUB_BYTES_HEX=$(openssl ec -in "$DIR/eth-key.pem" -pubout -outform DER 2>/dev/null \
  | xxd -p | tr -d '\n' | tail -c 128)
echo -e "  Public key x (32 bytes): ${YELLOW}${PUB_BYTES_HEX:0:64}${NC}"
echo -e "  Public key y (32 bytes): ${YELLOW}${PUB_BYTES_HEX:64}${NC}"
echo ""

# ─── Step 3: keccak256 → last 20 bytes ───────────────────────────────────────
echo -e "${BOLD}  Step 3: keccak256(pubkey_bytes) → last 20 bytes${NC}"
echo -e "  Using pycryptodome's Cryptodome.Hash.keccak (true keccak-256)"
echo ""

python3 - "$PUB_BYTES_HEX" << 'PYEOF'
import sys, json, os, hashlib
from Cryptodome.Hash import keccak

pub_hex = sys.argv[1]
pub_bytes = bytes.fromhex(pub_hex)

# keccak256 of the raw 64-byte pubkey (no 04 prefix)
k = keccak.new(digest_bits=256)
k.update(pub_bytes)
keccak_digest = k.hexdigest()
print(f"  keccak256(pubkey): {keccak_digest}")
print()

# Raw Ethereum address = last 40 hex chars (20 bytes)
raw_addr = keccak_digest[-40:]
print(f"  Raw address (last 20 bytes): {raw_addr}")
print()

# ─── Step 4: EIP-55 mixed-case checksum ──────────────────────────────────────
# EIP-55 rules:
#   1. Compute keccak256 of the lowercase hex address string
#   2. For each hex digit at position i: if addr_hash[i] >= 8 → uppercase, else lowercase
print("  Step 4: EIP-55 mixed-case checksum")
print("  Rule: for each address nibble, if keccak256(lowercase_addr)[i] >= 8 → uppercase")
k2 = keccak.new(digest_bits=256)
k2.update(raw_addr.lower().encode('utf-8'))
addr_hash = k2.hexdigest()
checksum_chars = []
for i, c in enumerate(raw_addr.lower()):
    if c.isdigit():
        checksum_chars.append(c)   # digits are unchanged
    elif int(addr_hash[i], 16) >= 8:
        checksum_chars.append(c.upper())   # uppercase if hash nibble >= 8
    else:
        checksum_chars.append(c.lower())   # lowercase otherwise
checksum_addr = '0x' + ''.join(checksum_chars)
print(f"  EIP-55 checksummed address: {checksum_addr}")
print()

# ─── Step 5: Build keystore JSON structure ───────────────────────────────────
print("  Step 5: Keystore JSON (web3 secret storage definition v3)")
print("  Real keystores use scrypt KDF (n=262144) — demo uses n=1024 for speed")
print("  The 'mac' field should be keccak256(decryption_key[16:32] || ciphertext)")
print()

password = b'demo-password-123'
salt = os.urandom(32)
iv   = os.urandom(16)

# scrypt KDF: n=1024 (demo speed), r=8, p=1, dklen=32
# Production: n=262144 (256k), r=8, p=1
derived_key = hashlib.scrypt(password, salt=salt, n=1024, r=8, p=1, dklen=32)

# UUID v4 (random)
uuid_bytes = os.urandom(16)
uuid_bytes = bytearray(uuid_bytes)
uuid_bytes[6] = (uuid_bytes[6] & 0x0f) | 0x40   # version 4
uuid_bytes[8] = (uuid_bytes[8] & 0x3f) | 0x80   # variant bits
def to_uuid(b):
    h = bytes(b).hex()
    return f"{h[0:8]}-{h[8:12]}-{h[12:16]}-{h[16:20]}-{h[20:32]}"

keystore = {
    "version": 3,
    "id": to_uuid(uuid_bytes),
    "address": checksum_addr[2:],   # EIP-55 address without 0x
    "crypto": {
        "cipher": "aes-128-ctr",
        "cipherparams": {
            "iv": iv.hex()
        },
        "ciphertext": "placeholder_ciphertext_field",
        "kdf": "scrypt",
        "kdfparams": {
            "dklen": 32,
            "n": 1024,
            "r": 8,
            "p": 1,
            "salt": salt.hex()
        },
        "mac": "placeholder_mac_keccak256(dk[16:32] || ciphertext)"
    }
}
print(json.dumps(keystore, indent=2))
PYEOF
echo ""
echo -e "  ${GREEN}✅ Ethereum keystore demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • Ethereum uses keccak256 (not SHA3-256) — different domain separation constant"
echo -e "  • Address = last 20 bytes of keccak256(uncompressed_pubkey_without_04_prefix)"
echo -e "  • EIP-55 checksum encodes validity info in letter case — checksum ≠ encoding"
echo -e "  • Keystore v3 uses scrypt KDF + AES-128-CTR + MAC for encrypted key storage"
