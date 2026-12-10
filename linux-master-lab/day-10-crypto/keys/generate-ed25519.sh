#!/bin/bash
# ============================================================
# Ed25519 Keypair Generation — Solana's curve
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║    Ed25519 KEYPAIR (SOLANA CURVE)    ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  Generating Ed25519 keypair...${NC}"
openssl genpkey -algorithm ed25519 -out "$DIR/ed25519-private.pem" 2>/dev/null
openssl pkey -in "$DIR/ed25519-private.pem" -pubout -out "$DIR/ed25519-public.pem" 2>/dev/null
echo -e "  ${GREEN}✅ Keys written to: $DIR${NC}"
echo ""

echo -e "${BOLD}  Curve details:${NC}"
echo -e "  Algorithm:  Ed25519 (EdDSA on Curve25519)"
echo -e "  Field:      255-bit prime: 2²⁵⁵ − 19"
echo -e "  Key size:   32 bytes private, 32 bytes public"
echo -e "  Sig size:   64 bytes (deterministic, no random nonce)"
echo -e "  Usage:      Solana, SSH keys, TLS 1.3, age encryption"
echo ""

echo -e "${BOLD}  Key info:${NC}"
openssl pkey -in "$DIR/ed25519-private.pem" -text -noout 2>/dev/null
echo ""

echo -e "${BOLD}  Public key (raw bytes in hex):${NC}"
PUB_HEX=$(openssl pkey -in "$DIR/ed25519-public.pem" -pubin -outform DER 2>/dev/null \
  | xxd -p | tr -d '\n' | tail -c 64)
echo -e "  ${YELLOW}${PUB_HEX}${NC}"
echo -e "  Length: ${#PUB_HEX} hex chars = $((${#PUB_HEX}/2)) bytes"
echo ""

# Simulate Solana-style base58 address
if python3 -c "import base58" 2>/dev/null; then
    SOL_ADDR=$(python3 -c "
import base58
key_hex = '${PUB_HEX}'
key_bytes = bytes.fromhex(key_hex)
print(base58.b58encode(key_bytes).decode())
")
    echo -e "${BOLD}  Solana-style address (base58 of pubkey):${NC}"
    echo -e "  ${GREEN}${SOL_ADDR}${NC}"
else
    echo -e "  ${YELLOW}  (Install python3-base58 to show Solana address: pip3 install base58)${NC}"
fi
echo ""

echo -e "${BOLD}  Sign and verify with EdDSA:${NC}"
echo "Solana ed25519 test message" > "$DIR/ed25519-message.txt"
openssl pkeyutl -sign \
  -inkey "$DIR/ed25519-private.pem" \
  -out "$DIR/ed25519-signature.bin" \
  -rawin \
  -in "$DIR/ed25519-message.txt" 2>/dev/null
VERIFY=$(openssl pkeyutl -verify \
  -pubin -inkey "$DIR/ed25519-public.pem" \
  -sigfile "$DIR/ed25519-signature.bin" \
  -rawin \
  -in "$DIR/ed25519-message.txt" 2>&1)
SIG_SIZE=$(wc -c < "$DIR/ed25519-signature.bin" 2>/dev/null || echo "?")
echo -e "  Signature size: ${SIG_SIZE} bytes"
echo -e "  Verification:   ${GREEN}$VERIFY${NC}"
echo ""
echo -e "  ${YELLOW}Compare to secp256k1 ECDSA: ~71 bytes vs Ed25519: 64 bytes${NC}"
