#!/usr/bin/env bash
set -euo pipefail
# ============================================================
# Mastering Ethereum Ch.5 — EIP-712 Typed Data Signing
# Structured data hashing and signing with domain separation
# ============================================================
# References:
#   EIP-712: https://eips.ethereum.org/EIPS/eip-712
#   EIP-191: https://eips.ethereum.org/EIPS/eip-191
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; RED='\033[0;31m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║   EIP-712 TYPED DATA SIGNING DEMO        ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${CYAN}  EIP-712 Overview:${NC}"
echo -e "  EIP-712 makes typed data signing human-readable in wallets."
echo -e "  Instead of signing an opaque 32-byte hash, the user sees:"
echo -e "    'Transfer to: 0xd3cd... Amount: 1000000000000000000 (1 ETH)'"
echo -e "  The hash includes domain separation → signatures for one app can't be"
echo -e "  replayed in a different app even if they sign the same data."
echo ""

# ─── Step 1: Generate a secp256k1 key for signing ────────────────────────────
echo -e "${BOLD}  Step 1: Generate secp256k1 signing key${NC}"
openssl ecparam -name secp256k1 -genkey -noout \
  -out "$DIR/eip712-key.pem" 2>/dev/null
echo -e "  ${GREEN}✅ Keypair generated${NC}"
echo ""

# ─── Steps 2–5: Python handles all hash construction ─────────────────────────
echo -e "${BOLD}  Steps 2–5: EIP-712 hash construction${NC}"
echo ""

python3 << 'PYEOF'
from Cryptodome.Hash import keccak

def k256(data: bytes) -> bytes:
    """keccak256 of data — returns 32-byte digest."""
    h = keccak.new(digest_bits=256)
    h.update(data)
    return h.digest()

def k256_hex(data: bytes) -> str:
    return k256(data).hex()

print("  Step 2: Type hashes — keccak256 of the type string")
print()

# ─── Type strings define the struct schema ─────────────────────────────────────
# EIP-712 TypeHash = keccak256("TypeName(type1 field1,type2 field2,...)")
# No spaces around commas or after the opening parenthesis
TRANSFER_TYPE_STR = b'Transfer(address to,uint256 amount)'
DOMAIN_TYPE_STR   = b'EIP712Domain(string name,uint256 chainId)'

transfer_typehash = k256(TRANSFER_TYPE_STR)
domain_typehash   = k256(DOMAIN_TYPE_STR)

print(f"  typeString:  Transfer(address to,uint256 amount)")
print(f"  typeHash:    {transfer_typehash.hex()}")
print()
print(f"  typeString:  EIP712Domain(string name,uint256 chainId)")
print(f"  typeHash:    {domain_typehash.hex()}")
print()

# ─── Step 3: Domain separator ─────────────────────────────────────────────────
print("  Step 3: Domain separator — prevents cross-dApp signature replay")
print()

# Domain struct: { name: "LabDApp", chainId: 1 }
# ABI encoding rules for EIP-712 struct fields:
#   string → keccak256(string_bytes)       (dynamic type: hash first)
#   uint256 → 32-byte big-endian           (static type: pad to 32 bytes)
#   address → 32-byte left-padded (zeros on left)  (static type)
name_hash = k256(b'LabDApp')
chain_id  = (1).to_bytes(32, 'big')   # chainId=1, padded to 32 bytes

domain_struct_encoded = domain_typehash + name_hash + chain_id
domain_separator = k256(domain_struct_encoded)

print(f"  Domain name hash:      {name_hash.hex()}")
print(f"    (keccak256(b'LabDApp') — string fields are hashed before encoding)")
print(f"  chainId (padded):      {chain_id.hex()}")
print(f"  domainSeparator:       {domain_separator.hex()}")
print()

# ─── Step 4: Struct hash for the Transfer message ─────────────────────────────
print("  Step 4: Struct hash for Transfer message")
print()

# Transfer struct: { to: 0xd3cda913..., amount: 1 ETH }
# address → 32 bytes, left-padded with zeros (address is 20 bytes → prepend 12 zero bytes)
# uint256 → 32 bytes, big-endian
to_addr  = bytes.fromhex('d3cda913deb6f279967fc1f1f65f7f5f1b1e3f4c')
to_padded = to_addr.rjust(32, b'\x00')    # address: left-pad to 32 bytes
amount    = (10**18).to_bytes(32, 'big')  # 1 ETH in wei, uint256 big-endian

struct_encoded = transfer_typehash + to_padded + amount
struct_hash = k256(struct_encoded)

print(f"  to (20 bytes): {to_addr.hex()}")
print(f"  to (padded to 32): {to_padded.hex()}")
print(f"  amount (uint256): {amount.hex()}")
print(f"  hashStruct:    {struct_hash.hex()}")
print()

# ─── Step 5: Final EIP-712 signing hash ───────────────────────────────────────
print("  Step 5: Final signing hash")
print()
print("  EIP-712 specifies the final hash as:")
print("  keccak256(0x1901 || domainSeparator || hashStruct)")
print()
print("  0x1901 = EIP-191 version byte 0x19 + EIP-712 domain byte 0x01")
print("  This prevents the signed bytes from being a valid RLP transaction.")
print()

prefix = bytes([0x19, 0x01])   # EIP-191 version 0x01 (EIP-712 structured data)
final_data = prefix + domain_separator + struct_hash
final_hash = k256(final_data)

print(f"  0x1901 prefix:    1901")
print(f"  domainSeparator:  {domain_separator.hex()}")
print(f"  hashStruct:       {struct_hash.hex()}")
print(f"  Final hash:       {final_hash.hex()}")

# Save the final hash to a file for openssl to sign
with open('/tmp/eip712-hash.bin', 'wb') as f:
    f.write(final_hash)
print()
print("  Saved final hash to /tmp/eip712-hash.bin for openssl signing")
PYEOF
echo ""

# ─── Step 6: Sign with openssl ────────────────────────────────────────────────
echo -e "${BOLD}  Step 6: Sign the raw 32-byte EIP-712 hash with secp256k1${NC}"
echo -e "  Using openssl pkeyutl -sign -rawin: signs the 32-byte hash bytes directly,"
echo -e "  exactly like an Ethereum wallet. There is NO extra digest —"
echo -e "  openssl dgst -sha256 -sign would sign SHA256(hash) instead, which is wrong"
echo -e "  for EIP-712 (the final hash is already the digest to be signed)."
echo ""

if openssl pkeyutl -sign \
  -inkey "$DIR/eip712-key.pem" \
  -rawin \
  -in /tmp/eip712-hash.bin \
  -out "$DIR/eip712-sig.der" 2>/dev/null; then
    echo -e "  ${GREEN}✅ Signature created: $DIR/eip712-sig.der${NC}"
    SIG_HEX=$(xxd -p "$DIR/eip712-sig.der" | tr -d '\n')
    echo -e "  Signature (DER, hex): ${YELLOW}${SIG_HEX:0:64}...${NC}"
    echo -e "  Signed input (32 bytes): the raw EIP-712 final hash, no pre-hashing"
else
    echo -e "  ${RED}❌ Signing failed${NC}"
    exit 1
fi
echo ""

# ─── Step 7: Verify the signature ─────────────────────────────────────────────
echo -e "${BOLD}  Step 7: Verify signature against the raw hash${NC}"
openssl ec -in "$DIR/eip712-key.pem" -pubout -out "$DIR/eip712-pub.pem" 2>/dev/null

VERIFY_RESULT=$(openssl pkeyutl -verify \
  -pubin \
  -inkey "$DIR/eip712-pub.pem" \
  -sigfile "$DIR/eip712-sig.der" \
  -rawin \
  -in /tmp/eip712-hash.bin 2>&1 || true)

if echo "$VERIFY_RESULT" | grep -q "Signature Verified Successfully"; then
    echo -e "  ${GREEN}✅ Signature verified against the raw EIP-712 hash!${NC}"
else
    echo -e "  ${RED}❌ Verification failed: $VERIFY_RESULT${NC}"
    exit 1
fi
echo ""
echo -e "  ${GREEN}✅ EIP-712 typed data signing demo complete!${NC}"
echo ""
echo -e "  ${CYAN}Key takeaways:${NC}"
echo -e "  • typeHash commits to the struct schema (prevents type confusion attacks)"
echo -e "  • domainSeparator commits to the dApp and chain (prevents cross-app replay)"
echo -e "  • 0x1901 prefix prevents the signed data from being a valid raw tx"
echo -e "  • string and bytes fields are hashed with keccak256 before ABI encoding"
echo -e "  • the wallet signs the 32-byte final hash DIRECTLY (pkeyutl -rawin), no SHA-256 pre-hash"
