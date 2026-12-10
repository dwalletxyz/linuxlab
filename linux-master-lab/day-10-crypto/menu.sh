#!/bin/bash
# ============================================================
# Day 10 — Cryptography & Blockchain Lab  |  Main Menu
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
D10="$LAB_DIR/day-10-crypto"

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

# ── helpers ────────────────────────────────────────────────────
run_script() {          # run_script <path>
  if [ -f "$1" ]; then
    bash "$1"
  else
    echo -e "  ${RED}Script not found: $1${NC}"
  fi
  echo ""
  echo -ne "  ${YELLOW}Press Enter to return...${NC}"
  read -r
}

open_note() {           # open_note <path>
  if [ -f "$1" ]; then
    if command -v bat &>/dev/null; then
      bat --paging=always "$1"
    else
      less "$1"
    fi
  else
    echo -e "  ${RED}File not found: $1${NC}"
    sleep 1
  fi
}

# ── banner ─────────────────────────────────────────────────────
banner() {
  clear
  echo -e "${CYAN}${BOLD}"
  echo "  ╔══════════════════════════════════════════════════════╗"
  echo "  ║   DAY 10 — CRYPTOGRAPHY & BLOCKCHAIN LAB            ║"
  echo "  ╚══════════════════════════════════════════════════════╝"
  echo -e "${NC}"
}

# ── sub-menus ──────────────────────────────────────────────────
menu_notes() {
  while true; do
    banner
    echo -e "${BOLD}  📖 NOTES & REFERENCE${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  Crypto Basics (hashing, encoding, symmetric, asymmetric)"
    echo -e "  ${GREEN}2)${NC}  Bitcoin Cryptographic Stack"
    echo -e "  ${GREEN}3)${NC}  Ethereum Cryptographic Stack"
    echo -e "  ${GREEN}4)${NC}  Solana Cryptographic Stack"
    echo -e "  ${GREEN}5)${NC}  Crypto Cheatsheet (all commands)"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1) open_note "$D10/notes/crypto-basics.md" ;;
      2) open_note "$D10/notes/bitcoin-crypto.md" ;;
      3) open_note "$D10/notes/ethereum-crypto.md" ;;
      4) open_note "$D10/notes/solana-crypto.md" ;;
      5) open_note "$D10/tools/crypto-cheatsheet.md" ;;
      b|B) return ;;
    esac
  done
}

menu_hashes() {
  while true; do
    banner
    echo -e "${BOLD}  #️⃣  HASHING DEMOS${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  Hash Algorithm Demo  (MD5, SHA1, SHA256, SHA512, RIPEMD160)"
    echo -e "  ${GREEN}2)${NC}  Rainbow Table / Salting Demo  (why salting matters)"
    echo -e "  ${GREEN}3)${NC}  View Sample Hashes File  (identify/crack practice data)"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1) run_script "$D10/hashes/hash-demo.sh" ;;
      2) run_script "$D10/hashes/rainbow-table-demo.sh" ;;
      3) open_note "$D10/hashes/sample-hashes.txt" ;;
      b|B) return ;;
    esac
  done
}

menu_keys() {
  while true; do
    banner
    echo -e "${BOLD}  🔑 KEY GENERATION & SIGNING${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  Generate RSA-2048 keypair  (encrypt/sign demo)"
    echo -e "  ${GREEN}2)${NC}  Generate secp256k1 keypair  (Bitcoin / Ethereum curve)"
    echo -e "  ${GREEN}3)${NC}  Generate Ed25519 keypair  (Solana curve)"
    echo -e "  ${GREEN}4)${NC}  Sign & Verify — All 3 Curves Side by Side"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1) run_script "$D10/keys/generate-rsa.sh" ;;
      2) run_script "$D10/keys/generate-ec.sh" ;;
      3) run_script "$D10/keys/generate-ed25519.sh" ;;
      4) run_script "$D10/keys/sign-verify.sh" ;;
      b|B) return ;;
    esac
  done
}

menu_bitcoin() {
  while true; do
    banner
    echo -e "${BOLD}  ₿  BITCOIN${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  Bitcoin Address Derivation  (step-by-step)"
    echo -e "  ${GREEN}2)${NC}  Bitcoin Transaction Signing  (conceptual walkthrough)"
    echo -e "  ${GREEN}3)${NC}  Read: Bitcoin README"
    echo -e "  ${GREEN}4)${NC}  Read: Full Bitcoin Crypto Features"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1) run_script "$D10/blockchain/bitcoin/btc-address.sh" ;;
      2) run_script "$D10/blockchain/bitcoin/btc-tx-sign.sh" ;;
      3) open_note "$D10/blockchain/bitcoin/README.md" ;;
      4) open_note "$D10/blockchain/bitcoin/btc-features.md" ;;
      b|B) return ;;
    esac
  done
}

menu_ethereum() {
  while true; do
    banner
    echo -e "${BOLD}  Ξ  ETHEREUM${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  Ethereum Address Derivation  (keccak-256 step-by-step)"
    echo -e "  ${GREEN}2)${NC}  EIP-191 Personal Sign Demo"
    echo -e "  ${GREEN}3)${NC}  Read: Ethereum README"
    echo -e "  ${GREEN}4)${NC}  Read: Full Ethereum Crypto Features"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1) run_script "$D10/blockchain/ethereum/eth-address.sh" ;;
      2) run_script "$D10/blockchain/ethereum/eth-sign.sh" ;;
      3) open_note "$D10/blockchain/ethereum/README.md" ;;
      4) open_note "$D10/blockchain/ethereum/eth-features.md" ;;
      b|B) return ;;
    esac
  done
}

menu_solana() {
  while true; do
    banner
    echo -e "${BOLD}  ◎  SOLANA${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  Solana Keypair Generation  (Ed25519)"
    echo -e "  ${GREEN}2)${NC}  Solana Sign & Verify  (EdDSA demo + tamper test)"
    echo -e "  ${GREEN}3)${NC}  Read: Solana README"
    echo -e "  ${GREEN}4)${NC}  Read: Full Solana Crypto Features"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1) run_script "$D10/blockchain/solana/sol-keygen.sh" ;;
      2) run_script "$D10/blockchain/solana/sol-sign.sh" ;;
      3) open_note "$D10/blockchain/solana/README.md" ;;
      4) open_note "$D10/blockchain/solana/sol-features.md" ;;
      b|B) return ;;
    esac
  done
}

menu_blockchain() {
  while true; do
    banner
    echo -e "${BOLD}  ⛓  BLOCKCHAIN SECTION${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  ₿  Bitcoin"
    echo -e "  ${GREEN}2)${NC}  Ξ  Ethereum"
    echo -e "  ${GREEN}3)${NC}  ◎  Solana"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1) menu_bitcoin ;;
      2) menu_ethereum ;;
      3) menu_solana ;;
      b|B) return ;;
    esac
  done
}

menu_challenges() {
  while true; do
    banner
    echo -e "${BOLD}  🏆 CHALLENGES${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  Challenge 01 — Hash Crack  (crack hashes from a wordlist)"
    echo -e "  ${GREEN}2)${NC}  Challenge 02 — Multi-Layer Decode  (peel back encoding layers)"
    echo -e "  ${GREEN}3)${NC}  Challenge 03 — Blockchain Crypto ID  (10-question quiz)"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1) run_script "$D10/challenges/challenge-01-hash-crack.sh" ;;
      2) run_script "$D10/challenges/challenge-02-decode.sh" ;;
      3) run_script "$D10/challenges/challenge-03-blockchain.sh" ;;
      b|B) return ;;
    esac
  done
}

menu_tools() {
  while true; do
    banner
    echo -e "${BOLD}  🛠  TOOLS${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC}  Hash Identifier  (guess type from hash string)"
    echo -e "  ${GREEN}2)${NC}  Encode / Decode Toolkit  (interactive 13-option menu)"
    echo -e "  ${RED}b)${NC}  Back"
    echo ""
    echo -ne "  Choice: "
    read -r c
    case "$c" in
      1)
        echo -ne "  Paste hash/address to identify (or press Enter for interactive mode): "
        read -r h
        if [ -n "$h" ]; then
          bash "$D10/tools/hash-identifier.sh" "$h"
        else
          bash "$D10/tools/hash-identifier.sh"
        fi
        echo -ne "  ${YELLOW}Press Enter to return...${NC}"; read -r
        ;;
      2) run_script "$D10/tools/encode-decode.sh" ;;
      b|B) return ;;
    esac
  done
}

# ── main menu ──────────────────────────────────────────────────
main_menu() {
  while true; do
    banner

    # Show current score
    if command -v python3 &>/dev/null && [ -f "$LAB_DIR/progress.json" ]; then
      python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
d = p['days'].get('day-10', {})
status = d.get('status','not started')
score  = d.get('score', 0)
print(f'  Day 10 status: {status}   |   Exercise score: {score}/10')
" 2>/dev/null
    fi

    echo ""
    echo -e "  ${BOLD}What do you want to do?${NC}"
    echo ""
    echo -e "  ${CYAN}── Learn ──────────────────────────────────${NC}"
    echo -e "  ${GREEN}1)${NC}  📖  Notes & Reference"
    echo -e "  ${GREEN}2)${NC}  #️⃣   Hashing Demos"
    echo -e "  ${GREEN}3)${NC}  🔑  Key Generation & Signing"
    echo -e "  ${GREEN}4)${NC}  ⛓   Blockchain  (Bitcoin / Ethereum / Solana)"
    echo ""
    echo -e "  ${CYAN}── Practice ───────────────────────────────${NC}"
    echo -e "  ${GREEN}5)${NC}  📝  Exercise  (10 graded tasks — saves score)"
    echo -e "  ${GREEN}6)${NC}  🏆  Challenges"
    echo ""
    echo -e "  ${CYAN}── Tools ──────────────────────────────────${NC}"
    echo -e "  ${GREEN}7)${NC}  🛠   Tools  (hash identifier, encode/decode toolkit)"
    echo ""
    echo -e "  ${RED}q)${NC}  Return to main lab menu"
    echo ""
    echo -ne "  Choice: "
    read -r choice

    case "$choice" in
      1) menu_notes ;;
      2) menu_hashes ;;
      3) menu_keys ;;
      4) menu_blockchain ;;
      5) run_script "$D10/exercise.sh" ;;
      6) menu_challenges ;;
      7) menu_tools ;;
      q|Q) return ;;
    esac
  done
}

main_menu
