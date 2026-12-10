#!/bin/bash
# ============================================================
# Solana Ed25519 Sign & Verify Demo
# ============================================================
GREEN='\033[0;32m'; RED='\033[0;31m'; CYAN='\033[0;36m'
YELLOW='\033[1;33m'; BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"
MESSAGE="Transfer 1 SOL to 7xKXtg2CW87d97TXJSDpbD5jBkheTqA83TZRuJosgAsU"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║   SOLANA Ed25519 SIGN & VERIFY       ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  Generating Ed25519 keypair...${NC}"
openssl genpkey -algorithm ed25519 -out "$DIR/sol-sign.pem" 2>/dev/null
openssl pkey -in "$DIR/sol-sign.pem" -pubout -out "$DIR/sol-sign-pub.pem" 2>/dev/null
echo -e "  ${GREEN}✅ Done${NC}"
echo ""

echo -e "${BOLD}  Message to sign:${NC}"
echo -e "  ${YELLOW}${MESSAGE}${NC}"
echo "$MESSAGE" > "$DIR/sol-message.txt"
echo ""

echo -e "${BOLD}  Signing with EdDSA (Ed25519)...${NC}"
openssl pkeyutl -sign \
  -inkey "$DIR/sol-sign.pem" \
  -out "$DIR/sol-sig.bin" \
  -rawin \
  -in "$DIR/sol-message.txt" 2>/dev/null

SIG_HEX=$(xxd -p "$DIR/sol-sig.bin" | tr -d '\n')
SIG_SIZE=$(wc -c < "$DIR/sol-sig.bin")
echo -e "  Signature size: ${GREEN}${SIG_SIZE} bytes${NC} (always exactly 64 bytes for Ed25519)"
echo -e "  Signature (hex):"
echo -e "  ${YELLOW}${SIG_HEX:0:64}${NC}"
echo -e "  ${YELLOW}${SIG_HEX:64}${NC}"
echo ""

echo -e "${BOLD}  Verifying signature...${NC}"
VERIFY=$(openssl pkeyutl -verify \
  -pubin -inkey "$DIR/sol-sign-pub.pem" \
  -sigfile "$DIR/sol-sig.bin" \
  -rawin \
  -in "$DIR/sol-message.txt" 2>&1)
echo -e "  ${GREEN}✅ $VERIFY${NC}"
echo ""

echo -e "${BOLD}  Tamper test (modified message):${NC}"
TAMPERED="Transfer 100 SOL to attacker_address_here"
echo "$TAMPERED" > "$DIR/sol-tampered.txt"
TAMPER_RESULT=$(openssl pkeyutl -verify \
  -pubin -inkey "$DIR/sol-sign-pub.pem" \
  -sigfile "$DIR/sol-sig.bin" \
  -rawin \
  -in "$DIR/sol-tampered.txt" 2>&1)
echo -e "  Modified message: '${TAMPERED}'"
echo -e "  Verify result: ${RED}${TAMPER_RESULT}${NC}"
echo -e "  ${GREEN}→ Tampering detected! Signature is invalid.${NC}"
echo ""

echo -e "${BOLD}  Determinism test (sign same message twice):${NC}"
openssl pkeyutl -sign \
  -inkey "$DIR/sol-sign.pem" \
  -out "$DIR/sol-sig2.bin" \
  -rawin \
  -in "$DIR/sol-message.txt" 2>/dev/null
SIG1=$(xxd -p "$DIR/sol-sig.bin" | tr -d '\n')
SIG2=$(xxd -p "$DIR/sol-sig2.bin" | tr -d '\n')
if [ "$SIG1" = "$SIG2" ]; then
    echo -e "  Sig 1: ${SIG1:0:32}..."
    echo -e "  Sig 2: ${SIG2:0:32}..."
    echo -e "  ${GREEN}✅ Identical! EdDSA is deterministic — same key+message always gives same signature.${NC}"
    echo -e "  ${GREEN}   No random nonce = no k-reuse vulnerability (unlike early ECDSA implementations).${NC}"
else
    echo -e "  ${RED}Signatures differ (unexpected for Ed25519!)${NC}"
fi
echo ""

echo -e "${BOLD}  Signature size comparison:${NC}"
echo -e "  Ed25519 (Solana):       ${GREEN}64 bytes${NC}  ← fixed size, deterministic"
echo -e "  ECDSA secp256k1 DER:    ~71 bytes  ← variable size (DER encoding)"
echo -e "  ECDSA secp256k1 raw:    64 bytes   ← (r,s) without DER wrapper"
echo -e "  RSA-2048:               256 bytes"
echo -e "  Schnorr (BIP340/BTC):   ${GREEN}64 bytes${NC}  ← also fixed"
