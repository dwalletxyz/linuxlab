#!/bin/bash
# ============================================================
# 🌍 Linux Master Lab — Multilingual Translation Viewer
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TRANS="$LAB_DIR/day-10-crypto/translations"

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

# ── language map ───────────────────────────────────────────────
declare -A LANG_NAME=(
  [km]="ភាសាខ្មែរ  Khmer"
  [id]="Bahasa Indonesia"
  [ja]="日本語  Japanese"
  [ko]="한국어  Korean"
  [zh]="中文  Chinese"
  [fr]="Français  French"
)
declare -A LANG_FLAG=(
  [km]="[KH]"
  [id]="[ID]"
  [ja]="[JP]"
  [ko]="[KR]"
  [zh]="[CN]"
  [fr]="[FR]"
)

LANGS=(km id ja ko zh fr)

# ── file map ───────────────────────────────────────────────────
declare -A FILE_LABEL=(
  [crypto-basics]="Cryptography Basics"
  [bitcoin-crypto]="Bitcoin Cryptographic Stack"
  [ethereum-crypto]="Ethereum Cryptographic Stack"
  [solana-crypto]="Solana Cryptographic Stack"
  [lab-readme]="Lab Overview (README)"
  [day10-readme]="Day 10 Overview"
  [cheatsheet]="Quick Cheat Sheet"
  [btc-features]="Bitcoin Full Features"
  [eth-features]="Ethereum Full Features"
  [sol-features]="Solana Full Features"
)

FILE_KEYS=(crypto-basics bitcoin-crypto ethereum-crypto solana-crypto lab-readme day10-readme cheatsheet btc-features eth-features sol-features)

# ── pager helper ───────────────────────────────────────────────
view_file() {
  local path="$1"
  if [ ! -f "$path" ]; then
    echo ""
    echo -e "  ${RED}File not found: $path${NC}"
    echo -e "  ${YELLOW}Translation not available for this selection.${NC}"
    echo ""
    echo -ne "  Press Enter to return..."; read -r
    return
  fi

  # Render at 120 cols regardless of terminal width — tables need
  # the extra room for multi-byte Khmer/CJK column content.
  # less flags:
  #   -R  = pass ANSI colour codes through
  #   -S  = chop long lines (no line-wrapping — prevents text smear)
  #   -X  = don't clear screen on exit
  #   -F  = quit immediately if everything fits in one screen
  #   -c  = repaint from top (clean redraws on resize)
  if command -v glow &>/dev/null; then
    glow --width 120 --style dark "$path" | less -RSXFc
  else
    LESSCHARSET=utf-8 less -RSXFc "$path"
  fi
}

# ── get file path for a key + lang ────────────────────────────
get_path() {
  local key="$1" lang="$2"
  case "$key" in
    crypto-basics)   echo "$TRANS/$lang/crypto-basics.md" ;;
    bitcoin-crypto)  echo "$TRANS/$lang/bitcoin-crypto.md" ;;
    ethereum-crypto) echo "$TRANS/$lang/ethereum-crypto.md" ;;
    solana-crypto)   echo "$TRANS/$lang/solana-crypto.md" ;;
    lab-readme)      echo "$TRANS/$lang/lab-readme.md" ;;
    day10-readme)    echo "$TRANS/$lang/day10-readme.md" ;;
    cheatsheet)      echo "$TRANS/$lang/cheatsheet.md" ;;
    btc-features)    echo "$TRANS/$lang/btc-features.md" ;;
    eth-features)    echo "$TRANS/$lang/eth-features.md" ;;
    sol-features)    echo "$TRANS/$lang/sol-features.md" ;;
  esac
}

# ── document menu for a chosen language ───────────────────────
doc_menu() {
  local lang="$1"
  local flag="${LANG_FLAG[$lang]}"
  local name="${LANG_NAME[$lang]}"

  while true; do
    clear
    echo -e "${CYAN}${BOLD}"
    echo "  ════════════════════════════════════════════════════════"
    echo -e "  ${flag}  ${name}"
    echo "  ════════════════════════════════════════════════════════"
    echo -e "${NC}"
    echo -e "  ${BOLD}Choose a document to read:${NC}"
    echo ""
    echo -e "  ${CYAN}── Cryptography Notes ────────────────────────${NC}"
    echo -e "  ${GREEN}1)${NC}  ${FILE_LABEL[crypto-basics]}"
    echo -e "  ${GREEN}2)${NC}  ${FILE_LABEL[bitcoin-crypto]}"
    echo -e "  ${GREEN}3)${NC}  ${FILE_LABEL[ethereum-crypto]}"
    echo -e "  ${GREEN}4)${NC}  ${FILE_LABEL[solana-crypto]}"
    echo ""
    echo -e "  ${CYAN}── Lab Documents ─────────────────────────────${NC}"
    echo -e "  ${GREEN}5)${NC}  ${FILE_LABEL[lab-readme]}"
    echo -e "  ${GREEN}6)${NC}  ${FILE_LABEL[day10-readme]}"
    echo -e "  ${GREEN}7)${NC}  ${FILE_LABEL[cheatsheet]}"
    echo ""
    echo -e "  ${CYAN}── Blockchain Feature Lists ──────────────────${NC}"
    echo -e "  ${GREEN}8)${NC}  ${FILE_LABEL[btc-features]}"
    echo -e "  ${GREEN}9)${NC}  ${FILE_LABEL[eth-features]}"
    echo -e "  ${GREEN}10)${NC} ${FILE_LABEL[sol-features]}"
    echo ""
    echo -e "  ${RED}b)${NC}  Back to language selection"
    echo ""
    echo -ne "  Choice: "
    read -r choice

    case "$choice" in
      1)  view_file "$(get_path crypto-basics   "$lang")"; clear ;;
      2)  view_file "$(get_path bitcoin-crypto  "$lang")"; clear ;;
      3)  view_file "$(get_path ethereum-crypto "$lang")"; clear ;;
      4)  view_file "$(get_path solana-crypto   "$lang")"; clear ;;
      5)  view_file "$(get_path lab-readme      "$lang")"; clear ;;
      6)  view_file "$(get_path day10-readme    "$lang")"; clear ;;
      7)  view_file "$(get_path cheatsheet      "$lang")"; clear ;;
      8)  view_file "$(get_path btc-features    "$lang")"; clear ;;
      9)  view_file "$(get_path eth-features    "$lang")"; clear ;;
      10) view_file "$(get_path sol-features    "$lang")"; clear ;;
      b|B) return ;;
    esac
  done
}

# ── direct-open mode: translate.sh km crypto-basics ───────────
if [ $# -eq 2 ]; then
  lang="$1"; key="$2"
  path="$(get_path "$key" "$lang")"
  if [ -f "$path" ]; then
    view_file "$path"
  else
    echo "File not found: $path"
  fi
  exit 0
fi

# ── direct lang mode: translate.sh km ─────────────────────────
if [ $# -eq 1 ]; then
  lang="$1"
  if [[ -n "${LANG_NAME[$lang]}" ]]; then
    doc_menu "$lang"
    exit 0
  else
    echo "Unknown language code: $1"
    echo "Valid codes: km id ja ko zh fr"
    exit 1
  fi
fi

# ── main language selection menu ───────────────────────────────
while true; do
  clear
  echo -e "${CYAN}${BOLD}"
  echo "  ════════════════════════════════════════════════════════"
  echo "  🌍  LINUX MASTER LAB — TRANSLATION VIEWER"
  echo "  ════════════════════════════════════════════════════════"
  echo -e "${NC}"
  echo -e "  ${BOLD}Select a language:${NC}"
  echo ""
  echo -e "  ${GREEN}1)${NC}  ${LANG_FLAG[km]}  ${LANG_NAME[km]}"
  echo -e "  ${GREEN}2)${NC}  ${LANG_FLAG[id]}  ${LANG_NAME[id]}"
  echo -e "  ${GREEN}3)${NC}  ${LANG_FLAG[ja]}  ${LANG_NAME[ja]}"
  echo -e "  ${GREEN}4)${NC}  ${LANG_FLAG[ko]}  ${LANG_NAME[ko]}"
  echo -e "  ${GREEN}5)${NC}  ${LANG_FLAG[zh]}  ${LANG_NAME[zh]}"
  echo -e "  ${GREEN}6)${NC}  ${LANG_FLAG[fr]}  ${LANG_NAME[fr]}"
  echo ""
  echo -e "  ${RED}q)${NC}  Quit"
  echo ""
  echo -ne "  Choice: "
  read -r choice

  case "$choice" in
    1) doc_menu km ;;
    2) doc_menu id ;;
    3) doc_menu ja ;;
    4) doc_menu ko ;;
    5) doc_menu zh ;;
    6) doc_menu fr ;;
    q|Q) echo -e "\n  ${GREEN}Goodbye! / Au revoir! / Mata ne! / Annyeong! / Zaijian! / Lia haoy!${NC}\n"; exit 0 ;;
  esac
done
