#!/bin/bash
# ============================================================
# DAY 01 — Navigation & File System
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'
score=0

header() {
  clear
  echo -e "${CYAN}${BOLD}"
  echo "  ╔══════════════════════════════════════╗"
  echo "  ║   DAY 01 — Navigation & File System  ║"
  echo "  ╚══════════════════════════════════════╝"
  echo -e "${NC}"
  echo -e "  ${YELLOW}Complete each task. Answer questions when prompted.${NC}"
  echo -e "  ${YELLOW}Type the EXACT command output unless told otherwise.${NC}"
  echo ""
}

check() {
  local task="$1"
  local expected="$2"
  local actual="$3"
  if [ "$actual" = "$expected" ]; then
    echo -e "  ${GREEN}✅ CORRECT!${NC} — $task"
    score=$((score+1))
  else
    echo -e "  ${RED}❌ WRONG${NC}   — $task"
    echo -e "     Expected: ${GREEN}$expected${NC}"
    echo -e "     Got:      ${RED}$actual${NC}"
  fi
}

header

# ── TASK 1 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 1: Print Working Directory${NC}"
echo -e "  Run: ${CYAN}pwd${NC}"
echo -e "  What is the full path of your home directory?"
echo -ne "  Your answer: "
read -r ans1
check "pwd output" "$HOME" "$ans1"
echo ""

# ── TASK 2 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 2: List Files${NC}"
echo -e "  Run: ${CYAN}ls -la /etc | wc -l${NC}"
echo -e "  How many total lines does that output?"
echo -ne "  Your answer: "
read -r ans2
expected2=$(ls -la /etc | wc -l)
check "ls -la /etc | wc -l" "$expected2" "$ans2"
echo ""

# ── TASK 3 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 3: Navigate Directories${NC}"
echo -e "  Run: ${CYAN}cd /var/log && pwd${NC}"
echo -e "  What does pwd print after cd /var/log?"
echo -ne "  Your answer: "
read -r ans3
check "cd /var/log && pwd" "/var/log" "$ans3"
echo ""

# ── TASK 4 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 4: File Type${NC}"
echo -e "  Run: ${CYAN}file /bin/ls${NC}"
echo -e "  Does the output contain the word 'ELF'? (yes/no)"
echo -ne "  Your answer: "
read -r ans4
result4=$(file /bin/ls | grep -c "ELF")
expected4="yes"
[ "$result4" -gt 0 ] && got4="yes" || got4="no"
check "file /bin/ls contains ELF" "$expected4" "$got4"
echo ""

# ── TASK 5 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 5: Stat a File${NC}"
echo -e "  Run: ${CYAN}stat /etc/hostname${NC}"
echo -e "  What is the filename shown in the stat output? (just the name, no path)"
echo -ne "  Your answer: "
read -r ans5
check "stat /etc/hostname filename" "hostname" "$ans5"
echo ""

# ── TASK 6 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 6: Basename & Dirname${NC}"
echo -e "  Run: ${CYAN}basename /usr/bin/python3${NC}"
echo -e "  What is the output?"
echo -ne "  Your answer: "
read -r ans6
expected6=$(basename /usr/bin/python3)
check "basename /usr/bin/python3" "$expected6" "$ans6"
echo ""

# ── TASK 7 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 7: Count Files in /etc${NC}"
echo -e "  Run: ${CYAN}ls /etc | wc -l${NC}"
echo -e "  How many entries are in /etc?"
echo -ne "  Your answer: "
read -r ans7
expected7=$(ls /etc | wc -l)
check "ls /etc | wc -l" "$expected7" "$ans7"
echo ""

# ── TASK 8 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 8: Find your shell${NC}"
echo -e "  Run: ${CYAN}echo \$SHELL${NC}"
echo -e "  What is your current shell?"
echo -ne "  Your answer: "
read -r ans8
check "echo \$SHELL" "$SHELL" "$ans8"
echo ""

# ── TASK 9 ─────────────────────────────────────────────────
echo -e "${BOLD}  TASK 9: Largest files in /usr/bin${NC}"
echo -e "  Run: ${CYAN}ls -S /usr/bin | head -1${NC}"
echo -e "  What is the name of the largest file in /usr/bin?"
echo -ne "  Your answer: "
read -r ans9
expected9=$(ls -S /usr/bin | head -1)
check "largest file in /usr/bin" "$expected9" "$ans9"
echo ""

# ── TASK 10 ────────────────────────────────────────────────
echo -e "${BOLD}  TASK 10: Realpath${NC}"
echo -e "  Run: ${CYAN}realpath ~${NC}"
echo -e "  What is the realpath of ~ (tilde)?"
echo -ne "  Your answer: "
read -r ans10
check "realpath ~" "$HOME" "$ans10"
echo ""

# ── RESULTS ────────────────────────────────────────────────
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 01 RESULTS: $score/10${NC}"
if [ "$score" -ge 8 ]; then
  echo -e "  ${GREEN}🏆 Excellent! You've mastered Day 1!${NC}"
elif [ "$score" -ge 5 ]; then
  echo -e "  ${YELLOW}👍 Good effort! Review the missed tasks.${NC}"
else
  echo -e "  ${RED}📖 Review the navigation section and try again.${NC}"
fi
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

# Save score
python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-01']['score']=$score
p['days']['day-01']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
if not p['started']: p['started']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
