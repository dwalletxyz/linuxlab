#!/bin/bash
# ============================================================
# Bitcoin Transaction Signing — Conceptual Walkthrough
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generated"
mkdir -p "$DIR"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║    BITCOIN TRANSACTION SIGNING       ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${BOLD}  Bitcoin Transaction Structure:${NC}"
echo ""
echo -e "  ┌─────────────────────────────────────┐"
echo -e "  │  Version (4 bytes)                  │"
echo -e "  │  Input count (varint)               │"
echo -e "  │  Inputs:                            │"
echo -e "  │    - Previous TXID (32 bytes)       │"
echo -e "  │    - Output index (4 bytes)         │"
echo -e "  │    - ScriptSig (unlocking script)   │"
echo -e "  │    - Sequence (4 bytes)             │"
echo -e "  │  Output count (varint)              │"
echo -e "  │  Outputs:                           │"
echo -e "  │    - Value in satoshis (8 bytes)    │"
echo -e "  │    - ScriptPubKey (locking script)  │"
echo -e "  │  Locktime (4 bytes)                 │"
echo -e "  └─────────────────────────────────────┘"
echo ""

echo -e "${BOLD}  Step 1: Create a fake transaction payload${NC}"
# Simulate raw transaction bytes (hex)
RAW_TX="01000000"                           # version
RAW_TX+="01"                               # 1 input
RAW_TX+="abcdef1234567890abcdef1234567890" # prev TXID (partial)
RAW_TX+="abcdef1234567890abcdef1234567890"
RAW_TX+="00000000"                         # output index 0
RAW_TX+="00"                               # empty scriptSig (before signing)
RAW_TX+="ffffffff"                         # sequence
RAW_TX+="01"                               # 1 output
RAW_TX+="00e1f50500000000"                 # 1 BTC in satoshis (little-endian)
RAW_TX+="00"                               # empty scriptPubKey (simplified)
RAW_TX+="00000000"                         # locktime
RAW_TX+="01000000"                         # SIGHASH_ALL

echo -e "  Raw TX hex (simplified): ${YELLOW}${RAW_TX}${NC}"
echo ""

echo -e "${BOLD}  Step 2: Double SHA-256 of transaction (sighash)${NC}"
SIGHASH=$(echo -n "$RAW_TX" | xxd -r -p \
  | sha256sum | awk '{print $1}' | xxd -r -p \
  | sha256sum | awk '{print $1}')
echo -e "  Sighash (z): ${YELLOW}${SIGHASH}${NC}"
echo ""
echo "$SIGHASH" > "$DIR/btc-sighash.txt"

echo -e "${BOLD}  Step 3: Generate a secp256k1 signing key${NC}"
openssl ecparam -name secp256k1 -genkey -noout -out "$DIR/btc-sign.pem" 2>/dev/null
openssl ec -in "$DIR/btc-sign.pem" -pubout -out "$DIR/btc-sign-pub.pem" 2>/dev/null
echo -e "  ${GREEN}✅ Keypair generated${NC}"
echo ""

echo -e "${BOLD}  Step 4: ECDSA sign the sighash${NC}"
echo -n "$SIGHASH" | xxd -r -p > "$DIR/sighash.bin"
openssl dgst -sha256 -sign "$DIR/btc-sign.pem" \
  -out "$DIR/btc-ecdsa-sig.der" "$DIR/sighash.bin" 2>/dev/null
SIG_HEX=$(xxd -p "$DIR/btc-ecdsa-sig.der" | tr -d '\n')
SIG_SIZE=$(wc -c < "$DIR/btc-ecdsa-sig.der")
echo -e "  Signature (DER, ${SIG_SIZE} bytes):"
echo -e "  ${YELLOW}${SIG_HEX}${NC}"
echo ""

echo -e "${BOLD}  Step 5: Verify the signature${NC}"
VERIFY=$(openssl dgst -sha256 -verify "$DIR/btc-sign-pub.pem" \
  -signature "$DIR/btc-ecdsa-sig.der" "$DIR/sighash.bin" 2>&1)
echo -e "  ${GREEN}$VERIFY${NC}"
echo ""

echo -e "${BOLD}  Step 6: ScriptSig structure (P2PKH)${NC}"
echo ""
echo -e "  ScriptSig = <sig_length> <DER_signature + SIGHASH_TYPE> <pubkey_length> <compressed_pubkey>"
echo ""
echo -e "  When a Bitcoin node validates:"
echo -e "  1. Runs ScriptSig (pushes sig and pubkey onto stack)"
echo -e "  2. Runs ScriptPubKey (OP_DUP OP_HASH160 <pubKeyHash> OP_EQUALVERIFY OP_CHECKSIG)"
echo -e "  3. Checks pubkey matches the hash in ScriptPubKey"
echo -e "  4. Verifies ECDSA signature against the sighash"
echo ""

echo -e "${CYAN}  Bitcoin TXID = SHA256(SHA256(signed_raw_transaction))${NC}"
TXID=$(cat "$DIR/btc-ecdsa-sig.der" | sha256sum | awk '{print $1}' | xxd -r -p | sha256sum | awk '{print $1}')
echo -e "  Simulated TXID: ${GREEN}${TXID}${NC}"
echo -e "  (In reality, the TXID covers the full serialized signed transaction)"
