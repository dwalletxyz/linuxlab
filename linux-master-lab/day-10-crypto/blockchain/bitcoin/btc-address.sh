#!/bin/bash
# ============================================================
# Bitcoin Address Derivation — Step-by-Step
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║   BITCOIN ADDRESS DERIVATION DEMO    ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  Step 1: Generate secp256k1 private key${NC}"
openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/btc-priv.pem" 2>/dev/null
PRIV_HEX=$(openssl ec -in "$DIR/btc-priv.pem" -text -noout 2>/dev/null \
  | grep -A 10 "priv:" | grep -v "priv:" | tr -d ' \n:' | head -c 64)
echo -e "  Private key (hex): ${YELLOW}${PRIV_HEX}${NC}"
echo ""

echo -e "${BOLD}  Step 2: Derive public key (secp256k1 × G)${NC}"
openssl ec -in "$DIR/btc-priv.pem" -pubout -outform DER \
  -out "$DIR/btc-pub.der" 2>/dev/null
openssl ec -in "$DIR/btc-priv.pem" -pubout -out "$DIR/btc-pub.pem" 2>/dev/null
PUB_HEX=$(openssl ec -in "$DIR/btc-priv.pem" -text -noout 2>/dev/null \
  | grep -A 20 "pub:" | grep -v "pub:" | tr -d ' \n:' | head -c 130)
echo -e "  Public key (uncompressed, 65 bytes): ${YELLOW}04${PUB_HEX}${NC}"
echo ""

echo -e "${BOLD}  Step 3: SHA-256 of public key${NC}"
# Extract raw pubkey bytes from DER (last 65 bytes for uncompressed)
PUB_SHA256=$(openssl ec -in "$DIR/btc-priv.pem" -pubout -outform DER 2>/dev/null \
  | tail -c 65 | sha256sum | awk '{print $1}')
echo -e "  SHA-256(pubkey): ${YELLOW}${PUB_SHA256}${NC}"
echo -e "  (32 bytes = 64 hex chars)"
echo ""

echo -e "${BOLD}  Step 4: RIPEMD-160 of SHA-256 (= Hash160)${NC}"
HASH160=$(echo -n "$PUB_SHA256" | xxd -r -p | openssl dgst -ripemd160 2>/dev/null | awk '{print $2}')
echo -e "  RIPEMD-160(SHA-256(pubkey)): ${YELLOW}${HASH160}${NC}"
echo -e "  (20 bytes = 40 hex chars — this is the 'pubKeyHash')"
echo ""

echo -e "${BOLD}  Step 5: Add version byte (0x00 = mainnet)${NC}"
VERSIONED="00${HASH160}"
echo -e "  Versioned payload: ${YELLOW}${VERSIONED}${NC}"
echo ""

echo -e "${BOLD}  Step 6: Double SHA-256 for checksum${NC}"
CHECKSUM=$(echo -n "$VERSIONED" | xxd -r -p \
  | sha256sum | awk '{print $1}' | xxd -r -p \
  | sha256sum | awk '{print $1}' | head -c 8)
echo -e "  Checksum (first 4 bytes): ${YELLOW}${CHECKSUM}${NC}"
echo ""

echo -e "${BOLD}  Step 7: Final payload (versioned + checksum)${NC}"
FINAL="${VERSIONED}${CHECKSUM}"
echo -e "  Final hex (25 bytes): ${YELLOW}${FINAL}${NC}"
echo ""

echo -e "${BOLD}  Step 8: Base58Check encode${NC}"
if python3 -c "import base58" 2>/dev/null; then
    BTC_ADDR=$(python3 -c "
import base58
data = bytes.fromhex('${FINAL}')
print(base58.b58encode(data).decode())
")
    echo -e "  ${GREEN}Bitcoin Address: ${BTC_ADDR}${NC}"
    echo -e "  (Starts with '1' = P2PKH mainnet address)"
else
    echo -e "  ${YELLOW}  To see the final address: pip3 install base58${NC}"
    echo -e "  ${YELLOW}  Then run this script again.${NC}"
    echo -e "  Final hex ready for base58: ${FINAL}"
fi
echo ""

echo -e "${CYAN}  Address derivation pipeline:${NC}"
echo -e "  privkey → secp256k1 → pubkey → SHA256 → RIPEMD160 → +ver+checksum → Base58Check"
echo ""
echo -e "  ${YELLOW}Note: Real wallets use compressed public keys (33 bytes, 02/03 prefix).${NC}"
echo -e "  ${YELLOW}      This demo uses uncompressed (65 bytes, 04 prefix) for clarity.${NC}"
