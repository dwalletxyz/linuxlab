#!/bin/bash
# ============================================================
# Ethereum EIP-191 Personal Sign Demo
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"
MESSAGE="Hello from the Linux crypto lab!"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║  ETHEREUM EIP-191 SIGNING DEMO       ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  EIP-191 Personal Sign Protocol:${NC}"
echo ""
echo -e "  When a dApp asks you to 'Sign Message', it uses EIP-191:"
echo -e "  1. Prepend: ${YELLOW}\\x19Ethereum Signed Message:\\n${NC} + message_length"
echo -e "  2. Hash: ${YELLOW}keccak-256(prefix + message)${NC}"
echo -e "  3. Sign with ECDSA secp256k1"
echo -e "  4. Signature = r (32 bytes) + s (32 bytes) + v (1 byte) = 65 bytes"
echo ""

echo -e "${BOLD}  Message: ${YELLOW}${MESSAGE}${NC}"
MSG_LEN=${#MESSAGE}
echo -e "  Message length: ${MSG_LEN} bytes"
echo ""

echo -e "${BOLD}  Step 1: Build the prefixed message${NC}"
PREFIXED_MSG="\x19Ethereum Signed Message:\n${MSG_LEN}${MESSAGE}"
echo -e "  Prefix: ${YELLOW}\\x19Ethereum Signed Message:\\n${MSG_LEN}${NC}"
echo ""

echo -e "${BOLD}  Step 2: keccak-256 hash of prefixed message${NC}"
if python3 -c "from Cryptodome.Hash import keccak" 2>/dev/null; then
    SIGN_HASH=$(python3 -c "
from Cryptodome.Hash import keccak
message = '${MESSAGE}'
prefix = '\x19Ethereum Signed Message:\n' + str(len(message))
data = (prefix + message).encode('utf-8')
k = keccak.new(digest_bits=256)
k.update(data)
print(k.hexdigest())
")
    echo -e "  keccak-256(prefixed): ${YELLOW}${SIGN_HASH}${NC}"
    echo ""

    echo -e "${BOLD}  Step 3: Generate a secp256k1 key and sign${NC}"
    openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/eth-sign.pem" 2>/dev/null
    openssl ec -in "$DIR/eth-sign.pem" -pubout -out "$DIR/eth-sign-pub.pem" 2>/dev/null

    echo -n "$SIGN_HASH" | xxd -r -p > "$DIR/eth-sign-hash.bin"
    openssl dgst -sha256 -sign "$DIR/eth-sign.pem" \
      -out "$DIR/eth-sig.der" "$DIR/eth-sign-hash.bin" 2>/dev/null

    SIG_HEX=$(xxd -p "$DIR/eth-sig.der" | tr -d '\n')
    SIG_SZ=$(wc -c < "$DIR/eth-sig.der")
    echo -e "  ${GREEN}✅ Signed!${NC}"
    echo -e "  Signature (DER, ${SIG_SZ} bytes): ${YELLOW}${SIG_HEX}${NC}"
    echo ""

    VERIFY=$(openssl dgst -sha256 -verify "$DIR/eth-sign-pub.pem" \
      -signature "$DIR/eth-sig.der" "$DIR/eth-sign-hash.bin" 2>&1)
    echo -e "  Verify: ${GREEN}${VERIFY}${NC}"
    echo ""

    echo -e "${BOLD}  Ethereum signature format (r, s, v):${NC}"
    echo -e "  Real Ethereum signatures are 65 bytes:"
    echo -e "  - r: 32 bytes (first half of ECDSA output)"
    echo -e "  - s: 32 bytes (second half)"
    echo -e "  - v: 1 byte (27 or 28, encodes which public key to recover)"
    echo -e "  Total: 65 bytes = 130 hex chars"
    echo -e "  OpenSSL DER encoding is slightly larger (71 bytes typical)"
    echo ""
else
    echo -e "  ${YELLOW}  Install pycryptodome to run full demo: pip3 install pycryptodome${NC}"
    echo ""
    echo -e "  ${BOLD}Fallback: SHA-256 based signing (conceptual demo):${NC}"
    openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/eth-sign.pem" 2>/dev/null
    openssl ec -in "$DIR/eth-sign.pem" -pubout -out "$DIR/eth-sign-pub.pem" 2>/dev/null
    echo "$MESSAGE" > "$DIR/eth-msg.txt"
    openssl dgst -sha256 -sign "$DIR/eth-sign.pem" -out "$DIR/eth-sig.der" "$DIR/eth-msg.txt" 2>/dev/null
    VERIFY=$(openssl dgst -sha256 -verify "$DIR/eth-sign-pub.pem" \
      -signature "$DIR/eth-sig.der" "$DIR/eth-msg.txt" 2>&1)
    echo -e "  Signed & verified with SHA-256 (keccak substitute): ${GREEN}${VERIFY}${NC}"
fi
echo ""
echo -e "  ${CYAN}Why EIP-191 matters:${NC}"
echo -e "  Without the prefix, a malicious dApp could ask you to 'sign a message'"
echo -e "  that is actually a valid transaction. The prefix makes this impossible."
