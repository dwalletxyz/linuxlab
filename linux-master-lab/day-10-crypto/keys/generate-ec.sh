#!/bin/bash
# ============================================================
# EC Keypair Generation — secp256k1 (Bitcoin / Ethereum curve)
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║   secp256k1 KEYPAIR (BTC / ETH)      ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  Generating secp256k1 EC keypair...${NC}"
openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/ec-secp256k1-private.pem" 2>/dev/null
openssl ec -in "$DIR/ec-secp256k1-private.pem" -pubout -out "$DIR/ec-secp256k1-public.pem" 2>/dev/null
echo -e "  ${GREEN}✅ Keys written to: $DIR${NC}"
echo ""

echo -e "${BOLD}  Curve parameters:${NC}"
echo -e "  Curve:  secp256k1"
echo -e "  Equation: y² = x³ + 7"
echo -e "  Field:  256-bit prime"
echo -e "  Usage:  Bitcoin, Ethereum, many altcoins"
echo ""

echo -e "${BOLD}  Key details:${NC}"
openssl ec -in "$DIR/ec-secp256k1-private.pem" -text -noout 2>/dev/null
echo ""

echo -e "${BOLD}  Raw private key (hex):${NC}"
PRIV_HEX=$(openssl ec -in "$DIR/ec-secp256k1-private.pem" -text -noout 2>/dev/null \
  | grep -A 4 "priv:" | tail -n +2 | tr -d ' \n:')
echo -e "  ${YELLOW}$PRIV_HEX${NC}"
echo -e "  Length: ${#PRIV_HEX} hex chars = $((${#PRIV_HEX}/2)) bytes"
echo ""

echo -e "${BOLD}  Compressed public key (33 bytes):${NC}"
# Export DER and extract public key bytes
openssl ec -in "$DIR/ec-secp256k1-private.pem" -pubout -outform DER \
  -out "$DIR/ec-pubkey.der" 2>/dev/null
echo -e "  DER file: $DIR/ec-pubkey.der"
echo -e "  PEM file: $DIR/ec-secp256k1-public.pem"
echo ""

echo -e "${BOLD}  Sign and verify with ECDSA (SHA-256):${NC}"
echo "secp256k1 test message" > "$DIR/ec-message.txt"
openssl dgst -sha256 -sign "$DIR/ec-secp256k1-private.pem" \
  -out "$DIR/ec-signature.der" "$DIR/ec-message.txt" 2>/dev/null
VERIFY=$(openssl dgst -sha256 -verify "$DIR/ec-secp256k1-public.pem" \
  -signature "$DIR/ec-signature.der" "$DIR/ec-message.txt" 2>&1)
SIG_SIZE=$(wc -c < "$DIR/ec-signature.der")
echo -e "  Signature size: ${SIG_SIZE} bytes (DER-encoded)"
echo -e "  Verification:   ${GREEN}$VERIFY${NC}"
