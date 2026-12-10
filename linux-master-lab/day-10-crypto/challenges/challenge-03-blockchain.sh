#!/bin/bash
# ============================================================
# Challenge 03 — Identify Blockchain Cryptographic Primitives
# Given real-world blockchain data, name the algorithm/chain
# ============================================================
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

score=0

mc() {   # multiple choice check
  local task="$1" correct="$2" answer="$3"
  if [ "${answer,,}" = "${correct,,}" ]; then
    echo -e "  ${GREEN}✅ CORRECT!${NC} — $task"
    score=$((score + 1))
  else
    echo -e "  ${RED}❌ WRONG${NC}   — $task  (answer: ${GREEN}$correct${NC})"
  fi
  echo ""
}

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║ CHALLENGE 03 — BLOCKCHAIN CRYPTO ID  ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  Study each piece of blockchain data and identify what it is."
echo ""

# ── Q1 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q1. What encoding is a Bitcoin address (P2PKH)?${NC}"
echo -e "  Example: ${YELLOW}1A1zP1eP5QGefi2DMPTfTL5SLmv7Divf Na${NC}"
echo -e "  (a) Hex   (b) Base64   (c) Base58Check   (d) Bech32"
echo -ne "  Your answer (a/b/c/d): "
read -r q1
mc "Bitcoin P2PKH address encoding" "c" "$q1"

# ── Q2 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q2. This is an Ethereum address. Which hash function produced it?${NC}"
echo -e "  ${YELLOW}0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045${NC}"
echo -e "  (a) SHA-256   (b) SHA3-256   (c) keccak-256   (d) RIPEMD-160"
echo -ne "  Your answer (a/b/c/d): "
read -r q2
mc "Ethereum address hash function" "c" "$q2"

# ── Q3 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q3. What elliptic curve does Solana use for signing?${NC}"
echo -e "  (a) secp256k1   (b) P-256   (c) Ed25519   (d) BLS12-381"
echo -ne "  Your answer (a/b/c/d): "
read -r q3
mc "Solana signing curve" "c" "$q3"

# ── Q4 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q4. How many bytes is a Solana Ed25519 signature?${NC}"
echo -e "  (a) 32   (b) 65   (c) 71   (d) 64"
echo -ne "  Your answer (a/b/c/d): "
read -r q4
mc "Solana signature size" "d" "$q4"

# ── Q5 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q5. Bitcoin's Proof of Work hashes the block header with:${NC}"
echo -e "  (a) SHA-256 once   (b) SHA-256 twice   (c) keccak-256   (d) SHA-512"
echo -ne "  Your answer (a/b/c/d): "
read -r q5
mc "Bitcoin PoW hash algorithm" "b" "$q5"

# ── Q6 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q6. A Bitcoin address starts with 'bc1q'. Which format is it?${NC}"
echo -e "  (a) P2PKH   (b) P2SH   (c) P2WPKH (Bech32)   (d) P2TR (Taproot)"
echo -ne "  Your answer (a/b/c/d): "
read -r q6
mc "bc1q address type" "c" "$q6"

# ── Q7 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q7. This Bitcoin TXID is 64 hex chars. What hash produced it?${NC}"
echo -e "  ${YELLOW}4a5e1e4baab89f3a32518a88c31bc87f618f76673e2cc77ab2127b7afdeda33b${NC}"
echo -e "  (a) MD5   (b) SHA-1   (c) SHA-256 once   (d) SHA-256 twice (SHA256d)"
echo -ne "  Your answer (a/b/c/d): "
read -r q7
mc "Bitcoin TXID hash" "d" "$q7"

# ── Q8 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q8. Ethereum validators (PoS) use which curve for attestations?${NC}"
echo -e "  (a) secp256k1   (b) Ed25519   (c) P-384   (d) BLS12-381"
echo -ne "  Your answer (a/b/c/d): "
read -r q8
mc "Ethereum PoS validator curve" "d" "$q8"

# ── Q9 ──────────────────────────────────────────────────────────
echo -e "${BOLD}  Q9. A Bitcoin address starts with '3'. What type is it?${NC}"
echo -e "  (a) P2PKH   (b) P2SH   (c) P2WPKH   (d) P2TR"
echo -ne "  Your answer (a/b/c/d): "
read -r q9
mc "Address starting with 3 is P2SH" "b" "$q9"

# ── Q10 ─────────────────────────────────────────────────────────
echo -e "${BOLD}  Q10. Solana's Proof of History is a chain of which operation?${NC}"
echo -e "  (a) ECDSA signatures   (b) Sequential SHA-256 hashes"
echo -e "  (c) AES encryption     (d) RSA decryption"
echo -ne "  Your answer (a/b/c/d): "
read -r q10
mc "Solana PoH mechanism" "b" "$q10"

echo -e "${CYAN}${BOLD}  ═══════════════════════════════════════${NC}"
echo -e "${BOLD}  📊 CHALLENGE 03 SCORE: $score/10${NC}"
[ "$score" -eq 10 ] && echo -e "  ${GREEN}🏆 Perfect! You know blockchain crypto cold.${NC}"
[ "$score" -ge 7 ] && [ "$score" -lt 10 ] && echo -e "  ${YELLOW}💡 Strong — review the notes in blockchain/ for the gaps.${NC}"
[ "$score" -lt 7 ] && echo -e "  ${RED}📖 Read btc-features.md / eth-features.md / sol-features.md${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════════════${NC}"
echo ""
echo -e "  Reference files:"
echo -e "  ${CYAN}  blockchain/bitcoin/btc-features.md${NC}"
echo -e "  ${CYAN}  blockchain/ethereum/eth-features.md${NC}"
echo -e "  ${CYAN}  blockchain/solana/sol-features.md${NC}"
