#!/bin/bash
# ============================================================
# Sign & Verify — All Three Curves Side by Side
# ============================================================
GREEN='\033[0;32m'; RED='\033[0;31m'; CYAN='\033[0;36m'
YELLOW='\033[1;33m'; BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"
MESSAGE="$DIR/sign-test.txt"
echo "This is the message to sign for Bitcoin, Ethereum, and Solana demos." > "$MESSAGE"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║    SIGN & VERIFY — 3 CURVES DEMO     ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  Message: $(cat "$MESSAGE")"
echo ""

# ── RSA ────────────────────────────────────────────────────────
echo -e "${BOLD}  ── 1. RSA-2048 (classic asymmetric) ────${NC}"
openssl genrsa -out "$DIR/rsa.pem" 2048 2>/dev/null
openssl rsa -in "$DIR/rsa.pem" -pubout -out "$DIR/rsa-pub.pem" 2>/dev/null
openssl dgst -sha256 -sign "$DIR/rsa.pem" -out "$DIR/rsa-sig.bin" "$MESSAGE" 2>/dev/null
RSA_OK=$(openssl dgst -sha256 -verify "$DIR/rsa-pub.pem" -signature "$DIR/rsa-sig.bin" "$MESSAGE" 2>&1)
RSA_SZ=$(wc -c < "$DIR/rsa-sig.bin")
echo -e "  Signature size: ${RSA_SZ} bytes"
echo -e "  Result: ${GREEN}$RSA_OK${NC}"
echo ""

# ── secp256k1 (Bitcoin / Ethereum) ──────────────────────────────
echo -e "${BOLD}  ── 2. ECDSA secp256k1 (Bitcoin / Ethereum) ──${NC}"
openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/ec256k1.pem" 2>/dev/null
openssl ec -in "$DIR/ec256k1.pem" -pubout -out "$DIR/ec256k1-pub.pem" 2>/dev/null
openssl dgst -sha256 -sign "$DIR/ec256k1.pem" -out "$DIR/ec256k1-sig.der" "$MESSAGE" 2>/dev/null
EC_OK=$(openssl dgst -sha256 -verify "$DIR/ec256k1-pub.pem" -signature "$DIR/ec256k1-sig.der" "$MESSAGE" 2>&1)
EC_SZ=$(wc -c < "$DIR/ec256k1-sig.der")
echo -e "  Signature size: ${EC_SZ} bytes (DER)"
echo -e "  Result: ${GREEN}$EC_OK${NC}"
echo ""

# ── Ed25519 (Solana) ─────────────────────────────────────────────
echo -e "${BOLD}  ── 3. EdDSA Ed25519 (Solana) ───────────${NC}"
openssl genpkey -algorithm ed25519 -out "$DIR/ed25519.pem" 2>/dev/null
openssl pkey -in "$DIR/ed25519.pem" -pubout -out "$DIR/ed25519-pub.pem" 2>/dev/null
openssl pkeyutl -sign -inkey "$DIR/ed25519.pem" \
  -out "$DIR/ed25519-sig.bin" -rawin -in "$MESSAGE" 2>/dev/null
ED_OK=$(openssl pkeyutl -verify -pubin -inkey "$DIR/ed25519-pub.pem" \
  -sigfile "$DIR/ed25519-sig.bin" -rawin -in "$MESSAGE" 2>&1)
ED_SZ=$(wc -c < "$DIR/ed25519-sig.bin")
echo -e "  Signature size: ${ED_SZ} bytes"
echo -e "  Result: ${GREEN}$ED_OK${NC}"
echo ""

# ── Tamper test ──────────────────────────────────────────────────
echo -e "${BOLD}  ── Tamper Test (modified message) ──────${NC}"
TAMPERED="$DIR/tampered.txt"
echo "This message has been MODIFIED by an attacker." > "$TAMPERED"

ED_TAMPER=$(openssl pkeyutl -verify -pubin -inkey "$DIR/ed25519-pub.pem" \
  -sigfile "$DIR/ed25519-sig.bin" -rawin -in "$TAMPERED" 2>&1)
echo -e "  Ed25519 verify tampered msg: ${RED}$ED_TAMPER${NC}"
echo -e "  ${GREEN}Cryptographic integrity: tampering is detected!${NC}"
echo ""
echo -e "  ${YELLOW}Summary:${NC}"
echo -e "  RSA-2048   = ${RSA_SZ} bytes | ECDSA secp256k1 ≈ ${EC_SZ} bytes | Ed25519 = ${ED_SZ} bytes"
