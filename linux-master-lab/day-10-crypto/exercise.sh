#!/bin/bash
# ============================================================
# DAY 10 — Cryptography & Hashing
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$LAB_DIR/day-10-crypto/workspace"
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'
score=0

check() {
  local task="$1"; local expected="$2"; local actual="$3"
  if [ "$actual" = "$expected" ]; then
    echo -e "  ${GREEN}✅ CORRECT!${NC} — $task"; score=$((score+1))
  else
    echo -e "  ${RED}❌ WRONG${NC}   — $task"
    echo -e "     Expected: ${GREEN}$expected${NC}  Got: ${RED}$actual${NC}"
  fi
}

rm -rf "$WORK" && mkdir -p "$WORK"
echo "Kali Linux Master" > "$WORK/plaintext.txt"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║    DAY 10 — Cryptography & Hashing   ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

# TASK 1
echo -e "${BOLD}  TASK 1: MD5 hash of a string${NC}"
echo -e "  Run: ${CYAN}echo -n 'password' | md5sum | awk '{print \$1}'${NC}"
echo -e "  What is the MD5 hash?"
echo -ne "  Your answer: "
read -r ans1
expected1=$(echo -n 'password' | md5sum | awk '{print $1}')
check "md5 of 'password'" "$expected1" "$ans1"
echo ""

# TASK 2
echo -e "${BOLD}  TASK 2: SHA256 hash${NC}"
echo -e "  Run: ${CYAN}echo -n 'kali' | sha256sum | awk '{print \$1}'${NC}"
echo -e "  What is the SHA256 hash of 'kali'?"
echo -ne "  Your answer: "
read -r ans2
expected2=$(echo -n 'kali' | sha256sum | awk '{print $1}')
check "sha256 of 'kali'" "$expected2" "$ans2"
echo ""

# TASK 3
echo -e "${BOLD}  TASK 3: Base64 encode${NC}"
echo -e "  Run: ${CYAN}echo -n 'Hello' | base64${NC}"
echo -e "  What is the base64 encoding?"
echo -ne "  Your answer: "
read -r ans3
expected3=$(echo -n 'Hello' | base64)
check "base64 of 'Hello'" "$expected3" "$ans3"
echo ""

# TASK 4
echo -e "${BOLD}  TASK 4: Base64 decode${NC}"
echo -e "  Run: ${CYAN}echo 'S2FsaQ==' | base64 -d${NC}"
echo -e "  What does it decode to?"
echo -ne "  Your answer: "
read -r ans4
expected4=$(echo 'S2FsaQ==' | base64 -d)
check "base64 decode S2FsaQ==" "$expected4" "$ans4"
echo ""

# TASK 5
echo -e "${BOLD}  TASK 5: Hash a file${NC}"
echo -e "  Run: ${CYAN}sha256sum $WORK/plaintext.txt | awk '{print \$1}'${NC}"
echo -e "  What is the SHA256 of plaintext.txt?"
echo -ne "  Your answer: "
read -r ans5
expected5=$(sha256sum "$WORK/plaintext.txt" | awk '{print $1}')
check "sha256sum of plaintext.txt" "$expected5" "$ans5"
echo ""

# TASK 6
echo -e "${BOLD}  TASK 6: Hex encode${NC}"
echo -e "  Run: ${CYAN}echo -n 'AB' | xxd -p${NC}"
echo -e "  What is the hex output?"
echo -ne "  Your answer: "
read -r ans6
expected6=$(echo -n 'AB' | xxd -p)
check "hex of 'AB'" "$expected6" "$ans6"
echo ""

# TASK 7
echo -e "${BOLD}  TASK 7: Generate random bytes${NC}"
echo -e "  Run: ${CYAN}openssl rand -hex 8${NC}"
echo -e "  How many characters long is a hex-encoded 8-byte value?"
echo -ne "  Your answer: "
read -r ans7
check "hex-encoded 8 bytes length" "16" "$ans7"
echo ""

# TASK 8
echo -e "${BOLD}  TASK 8: ROT13${NC}"
echo -e "  Run: ${CYAN}echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'${NC}"
echo -e "  What is 'Hello' in ROT13?"
echo -ne "  Your answer: "
read -r ans8
expected8=$(echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m')
check "ROT13 of Hello" "$expected8" "$ans8"
echo ""

# TASK 9
echo -e "${BOLD}  TASK 9: Hash length knowledge${NC}"
echo -e "  How many characters is a SHA256 hash in hex?"
echo -ne "  Your answer: "
read -r ans9
check "SHA256 hex length" "64" "$ans9"
echo ""

# TASK 10
echo -e "${BOLD}  TASK 10: Identify hash type${NC}"
echo -e "  Hash: 5f4dcc3b5aa765d61d8327deb882cf99"
echo -e "  Which type? (a) SHA1  (b) MD5  (c) SHA256  (d) SHA512"
echo -ne "  Your answer (a/b/c/d): "
read -r ans10
check "identify MD5 hash (32 chars)" "b" "${ans10,,}"
echo ""

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 10 RESULTS: $score/10${NC}"
[ "$score" -ge 8 ] && echo -e "  ${GREEN}🏆 Excellent!${NC}"
[ "$score" -ge 5 ] && [ "$score" -lt 8 ] && echo -e "  ${YELLOW}👍 Good!${NC}"
[ "$score" -lt 5 ] && echo -e "  ${RED}📖 Review the crypto section.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-10']['score']=$score
p['days']['day-10']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
