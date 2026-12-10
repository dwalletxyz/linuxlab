#!/bin/bash
# ============================================================
# Solana Keypair Generation — Ed25519 Demo
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║    SOLANA KEYPAIR GENERATION         ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  Generating Ed25519 keypair (Solana curve)...${NC}"
openssl genpkey -algorithm ed25519 -out "$DIR/sol-priv.pem" 2>/dev/null
openssl pkey -in "$DIR/sol-priv.pem" -pubout -out "$DIR/sol-pub.pem" 2>/dev/null
echo -e "  ${GREEN}✅ Keypair generated${NC}"
echo ""

echo -e "${BOLD}  Curve Information:${NC}"
echo -e "  Algorithm:     Ed25519 (Edwards-curve DSA)"
echo -e "  Base curve:    Curve25519 (Twisted Edwards form)"
echo -e "  Field prime:   2²⁵⁵ − 19"
echo -e "  Private key:   32 bytes (seed)"
echo -e "  Public key:    32 bytes (always fits in 32 bytes)"
echo -e "  Signature:     64 bytes (deterministic, no random nonce)"
echo ""

echo -e "${BOLD}  Key Details:${NC}"
openssl pkey -in "$DIR/sol-priv.pem" -text -noout 2>/dev/null
echo ""

echo -e "${BOLD}  Raw public key bytes (hex):${NC}"
PUB_HEX=$(openssl pkey -in "$DIR/sol-pub.pem" -pubin -outform DER 2>/dev/null \
  | xxd -p | tr -d '\n' | tail -c 64)
echo -e "  ${YELLOW}${PUB_HEX}${NC}"
echo -e "  Length: ${#PUB_HEX} hex chars = $((${#PUB_HEX}/2)) bytes"
echo ""

echo -e "${BOLD}  Solana Address (Base58 of public key):${NC}"
if python3 -c "import base58" 2>/dev/null; then
    SOL_ADDR=$(python3 -c "
import base58
key_bytes = bytes.fromhex('${PUB_HEX}')
print(base58.b58encode(key_bytes).decode())
")
    echo -e "  ${GREEN}${SOL_ADDR}${NC}"
    echo -e "  Length: ${#SOL_ADDR} characters"
    echo ""
    echo -e "  ${YELLOW}Note: The Solana address IS the public key (no hashing step).${NC}"
    echo -e "  ${YELLOW}      Compare to Bitcoin (hashed) and Ethereum (keccak-256 tail).${NC}"
else
    echo -e "  ${YELLOW}  To show Solana address: pip3 install base58${NC}"
    echo -e "  Raw pubkey hex: ${PUB_HEX}"
fi
echo ""

echo -e "${BOLD}  solana-keygen JSON format (if CLI installed):${NC}"
if command -v solana-keygen &>/dev/null; then
    solana-keygen new --no-passphrase --silent --outfile "$DIR/sol-keypair.json"
    SOL_PUBKEY=$(solana-keygen pubkey "$DIR/sol-keypair.json")
    echo -e "  ${GREEN}Public key: ${SOL_PUBKEY}${NC}"
    echo -e "  Keypair file: $DIR/sol-keypair.json"
    echo -e "  Format: JSON array of 64 integers [seed_bytes..., pubkey_bytes...]"
else
    echo -e "  ${YELLOW}  (Install solana CLI to use solana-keygen: https://docs.solana.com/cli/install-solana-cli-tools)${NC}"
fi
echo ""

echo -e "${BOLD}  PEM files saved:${NC}"
echo -e "  Private: $DIR/sol-priv.pem"
echo -e "  Public:  $DIR/sol-pub.pem"
