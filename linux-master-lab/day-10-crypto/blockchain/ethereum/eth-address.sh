#!/bin/bash
# ============================================================
# Ethereum Address Derivation — Step-by-Step
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║  ETHEREUM ADDRESS DERIVATION DEMO    ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  Step 1: Generate secp256k1 private key${NC}"
openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/eth-priv.pem" 2>/dev/null
PRIV_HEX=$(openssl ec -in "$DIR/eth-priv.pem" -text -noout 2>/dev/null \
  | grep -A 10 "priv:" | grep -v "priv:" | tr -d ' \n:' | head -c 64)
echo -e "  Private key (hex): ${YELLOW}${PRIV_HEX}${NC}"
echo ""

echo -e "${BOLD}  Step 2: Derive uncompressed public key (64 bytes, no 04 prefix)${NC}"
openssl ec -in "$DIR/eth-priv.pem" -pubout -outform DER \
  -out "$DIR/eth-pub.der" 2>/dev/null
# Ethereum uses the 64-byte uncompressed pubkey (strip the 04 prefix + ASN.1 header)
PUB_BYTES_HEX=$(openssl ec -in "$DIR/eth-priv.pem" -pubout -outform DER 2>/dev/null \
  | xxd -p | tr -d '\n' | tail -c 128)
echo -e "  Public key (64 bytes): ${YELLOW}${PUB_BYTES_HEX}${NC}"
echo ""

echo -e "${BOLD}  Step 3: keccak-256 hash of public key${NC}"
echo -e "  ${YELLOW}Note: Ethereum uses keccak-256, NOT SHA3-256 (different padding!)${NC}"
if python3 -c "from Cryptodome.Hash import keccak" 2>/dev/null; then
    KECCAK=$(python3 -c "
from Cryptodome.Hash import keccak
pubkey_hex = '${PUB_BYTES_HEX}'
pubkey_bytes = bytes.fromhex(pubkey_hex)
k = keccak.new(digest_bits=256)
k.update(pubkey_bytes)
print(k.hexdigest())
")
    echo -e "  keccak-256(pubkey): ${YELLOW}${KECCAK}${NC}"
    echo ""

    echo -e "${BOLD}  Step 4: Take last 20 bytes (40 hex chars)${NC}"
    RAW_ADDR="${KECCAK: -40}"
    echo -e "  Raw address: ${YELLOW}${RAW_ADDR}${NC}"
    echo ""

    echo -e "${BOLD}  Step 5: Add 0x prefix${NC}"
    ETH_ADDR="0x${RAW_ADDR}"
    echo -e "  ${GREEN}Ethereum Address: ${ETH_ADDR}${NC}"
    echo ""

    echo -e "${BOLD}  Step 6: EIP-55 Checksum (mixed-case verification)${NC}"
    CHECKSUM_ADDR=$(python3 -c "
from Cryptodome.Hash import keccak
addr = '${RAW_ADDR}'.lower()
k = keccak.new(digest_bits=256)
k.update(addr.encode('utf-8'))
addr_hash = k.hexdigest()
result = ''
for i, c in enumerate(addr):
    if c.isdigit():
        result += c
    elif int(addr_hash[i], 16) >= 8:
        result += c.upper()
    else:
        result += c.lower()
print('0x' + result)
")
    echo -e "  ${GREEN}Checksummed: ${CHECKSUM_ADDR}${NC}"
    echo ""

elif python3 -c "import web3" 2>/dev/null; then
    echo -e "  Using web3.py for keccak-256..."
    ETH_ADDR=$(python3 -c "
from web3 import Web3
pubkey_hex = '${PUB_BYTES_HEX}'
pubkey_bytes = bytes.fromhex(pubkey_hex)
addr = '0x' + Web3.keccak(pubkey_bytes).hex()[-40:]
print(Web3.to_checksum_address(addr))
")
    echo -e "  ${GREEN}Ethereum Address: ${ETH_ADDR}${NC}"
else
    echo -e "  ${YELLOW}  To complete this demo, install pycryptodome:${NC}"
    echo -e "  ${CYAN}  pip3 install pycryptodome${NC}"
    echo -e "  ${YELLOW}  Or install web3.py:${NC}"
    echo -e "  ${CYAN}  pip3 install web3${NC}"
    echo ""
    echo -e "  SHA3-256 (for comparison — this is WRONG for Ethereum):${NC}"
    SHA3=$(openssl dgst -sha3-256 "$DIR/eth-pub.der" 2>/dev/null | awk '{print $2}' | tail -c 41)
    echo -e "  SHA3-256 last 20 bytes: 0x${SHA3}"
fi
echo ""
echo -e "  ${CYAN}Bitcoin vs Ethereum address derivation:${NC}"
echo -e "  Bitcoin:  SHA-256 → RIPEMD-160 → Base58Check"
echo -e "  Ethereum: keccak-256 → last 20 bytes → 0x hex"
