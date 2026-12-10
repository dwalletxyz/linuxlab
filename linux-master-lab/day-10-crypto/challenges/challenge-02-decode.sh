#!/bin/bash
# ============================================================
# Challenge 02 — Multi-Layer Encoding Decode
# Peel back each layer to reveal the hidden message
# ============================================================
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

score=0

check() {
  local task="$1" expected="$2" actual="$3"
  if [ "$actual" = "$expected" ]; then
    echo -e "  ${GREEN}✅ CORRECT!${NC} — $task"
    score=$((score + 1))
  else
    echo -e "  ${RED}❌ WRONG${NC}   — $task"
    echo -e "     Expected: ${GREEN}$expected${NC}"
    echo -e "     Got:      ${RED}$actual${NC}"
  fi
  echo ""
}

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║  CHALLENGE 02 — MULTI-LAYER DECODE   ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  Peel back each encoding layer to find the hidden value."
echo -e "  Hint: use  base64 -d,  xxd -r -p,  tr  and  rev  commands."
echo ""

# ── Layer 1: simple Base64 ──────────────────────────────────────
echo -e "${BOLD}  TASK 1 — Base64 decode${NC}"
ENCODED1="S2FsaUxpbnV4"
echo -e "  Encoded:  ${YELLOW}${ENCODED1}${NC}"
echo -e "  Command:  ${CYAN}echo '${ENCODED1}' | base64 -d${NC}"
echo -ne "  Your answer: "
read -r ans1
check "base64 decode S2FsaUxpbnV4" "$(echo "$ENCODED1" | base64 -d)" "$ans1"

# ── Layer 2: double Base64 ──────────────────────────────────────
echo -e "${BOLD}  TASK 2 — Double Base64 decode${NC}"
INNER2="Blockchain"
ENCODED2=$(echo -n "$INNER2" | base64 | base64)
echo -e "  Encoded (2×):  ${YELLOW}${ENCODED2}${NC}"
echo -e "  Command:  ${CYAN}echo '${ENCODED2}' | base64 -d | base64 -d${NC}"
echo -ne "  Your answer: "
read -r ans2
check "double base64 decode" "$INNER2" "$ans2"

# ── Layer 3: hex → ASCII ────────────────────────────────────────
echo -e "${BOLD}  TASK 3 — Hex decode${NC}"
INNER3="secp256k1"
ENCODED3=$(echo -n "$INNER3" | xxd -p | tr -d '\n')
echo -e "  Hex:  ${YELLOW}${ENCODED3}${NC}"
echo -e "  Command:  ${CYAN}echo '${ENCODED3}' | xxd -r -p${NC}"
echo -ne "  Your answer: "
read -r ans3
check "hex decode" "$INNER3" "$ans3"

# ── Layer 4: ROT13 ──────────────────────────────────────────────
echo -e "${BOLD}  TASK 4 — ROT13 decode${NC}"
INNER4="Ed25519"
ENCODED4=$(echo -n "$INNER4" | tr 'A-Za-z' 'N-ZA-Mn-za-m')
echo -e "  ROT13:  ${YELLOW}${ENCODED4}${NC}"
echo -e "  Command:  ${CYAN}echo '${ENCODED4}' | tr 'A-Za-z' 'N-ZA-Mn-za-m'${NC}"
echo -ne "  Your answer: "
read -r ans4
check "ROT13 decode" "$INNER4" "$ans4"

# ── Layer 5: reversed Base64 ────────────────────────────────────
echo -e "${BOLD}  TASK 5 — Reversed then Base64 decode${NC}"
INNER5="keccak256"
ENCODED5=$(echo -n "$INNER5" | base64 | rev)
echo -e "  Reversed Base64:  ${YELLOW}${ENCODED5}${NC}"
echo -e "  Command:  ${CYAN}echo '${ENCODED5}' | rev | base64 -d${NC}"
echo -ne "  Your answer: "
read -r ans5
check "rev | base64 -d" "$INNER5" "$ans5"

# ── Layer 6: hex → base64 ───────────────────────────────────────
echo -e "${BOLD}  TASK 6 — Hex-encoded Base64${NC}"
INNER6="RIPEMD160"
B64_6=$(echo -n "$INNER6" | base64)
ENCODED6=$(echo -n "$B64_6" | xxd -p | tr -d '\n')
echo -e "  Data:  ${YELLOW}${ENCODED6}${NC}"
echo -e "  Hint:  It is hex-encoded Base64. Decode hex first, then Base64."
echo -e "  Command:  ${CYAN}echo '${ENCODED6}' | xxd -r -p | base64 -d${NC}"
echo -ne "  Your answer: "
read -r ans6
check "hex then base64 decode" "$INNER6" "$ans6"

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 CHALLENGE 02 SCORE: $score/6${NC}"
[ "$score" -eq 6 ] && echo -e "  ${GREEN}🏆 Flawless! You are a decode master.${NC}"
[ "$score" -ge 4 ] && [ "$score" -lt 6 ] && echo -e "  ${YELLOW}👍 Good run — review the layers you missed.${NC}"
[ "$score" -lt 4 ] && echo -e "  ${RED}📖 Tip: run each command manually in your terminal first.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
