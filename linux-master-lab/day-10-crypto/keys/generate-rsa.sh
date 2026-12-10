#!/bin/bash
# ============================================================
# RSA Keypair Generation Demo
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║       RSA KEYPAIR GENERATION         ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  Generating RSA-2048 keypair...${NC}"
openssl genrsa -out "$DIR/rsa-private.pem" 2048 2>/dev/null
openssl rsa -in "$DIR/rsa-private.pem" -pubout -out "$DIR/rsa-public.pem" 2>/dev/null
echo -e "  ${GREEN}✅ Keys written to: $DIR${NC}"
echo ""

echo -e "${BOLD}  Private key info:${NC}"
openssl rsa -in "$DIR/rsa-private.pem" -text -noout 2>/dev/null | head -20
echo ""

echo -e "${BOLD}  Public key (PEM format):${NC}"
cat "$DIR/rsa-public.pem"
echo ""

echo -e "${BOLD}  Encrypt / Decrypt round-trip:${NC}"
echo "Secret message for RSA demo" > "$DIR/plaintext.txt"
openssl rsautl -encrypt -pubin -inkey "$DIR/rsa-public.pem" \
  -in "$DIR/plaintext.txt" -out "$DIR/encrypted.bin" 2>/dev/null
openssl rsautl -decrypt -inkey "$DIR/rsa-private.pem" \
  -in "$DIR/encrypted.bin" -out "$DIR/decrypted.txt" 2>/dev/null
echo -e "  Original : $(cat "$DIR/plaintext.txt")"
echo -e "  Decrypted: $(cat "$DIR/decrypted.txt")"
echo ""

echo -e "${BOLD}  Sign / Verify round-trip:${NC}"
openssl dgst -sha256 -sign "$DIR/rsa-private.pem" \
  -out "$DIR/signature.bin" "$DIR/plaintext.txt" 2>/dev/null
VERIFY=$(openssl dgst -sha256 -verify "$DIR/rsa-public.pem" \
  -signature "$DIR/signature.bin" "$DIR/plaintext.txt" 2>&1)
echo -e "  Result: ${GREEN}$VERIFY${NC}"
echo ""
echo -e "  ${YELLOW}Files saved in: $DIR${NC}"
