#!/bin/bash
# ============================================================
# 🏆 CHALLENGE 01 — System Recon (CTF Style)
# ============================================================
# Complete all tasks using only Linux commands
# No hints — figure it out yourself!
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'
score=0
total=8

check() {
  local task="$1"; local expected="$2"; local actual="$3"
  if [ "$actual" = "$expected" ]; then
    echo -e "  ${GREEN}✅ +1 POINT — $task${NC}"; score=$((score+1))
  else
    echo -e "  ${RED}✗ MISSED  — $task${NC}"
    echo -e "     Hint: Expected ${GREEN}$expected${NC}"
  fi
}

clear
echo -e "${YELLOW}${BOLD}"
echo "  ┌─────────────────────────────────────────┐"
echo "  │  🏆 CHALLENGE 01 — System Recon          │"
echo "  │  Difficulty: ⭐⭐☆☆☆  (Beginner)         │"
echo "  └─────────────────────────────────────────┘"
echo -e "${NC}"
echo -e "  ${CYAN}Answer each question using Linux commands.${NC}"
echo -e "  ${CYAN}No looking at previous exercises!${NC}"
echo ""

echo -e "${BOLD}  Q1: What is the OS name on this system?${NC}"
echo -e "  Hint: check /etc/os-release"
echo -ne "  > "
read -r a1
expected1=$(grep '^NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')
check "OS name" "$expected1" "$a1"
echo ""

echo -e "${BOLD}  Q2: How many users have /bin/bash as their shell?${NC}"
echo -e "  Hint: grep /etc/passwd"
echo -ne "  > "
read -r a2
expected2=$(grep -c '/bin/bash' /etc/passwd)
check "bash users count" "$expected2" "$a2"
echo ""

echo -e "${BOLD}  Q3: What is the size of /etc/passwd in bytes?${NC}"
echo -ne "  > "
read -r a3
expected3=$(wc -c < /etc/passwd)
check "/etc/passwd size" "$expected3" "$a3"
echo ""

echo -e "${BOLD}  Q4: How many network interfaces does 'ip a' show?${NC}"
echo -e "  Hint: count lines with numbers like '1:' '2:'"
echo -ne "  > "
read -r a4
expected4=$(ip a | grep -c '^[0-9]')
check "network interface count" "$expected4" "$a4"
echo ""

echo -e "${BOLD}  Q5: What is total RAM in MB? (round to nearest 100)${NC}"
echo -e "  Hint: free -m"
echo -ne "  > "
read -r a5
ram_mb=$(free -m | awk '/^Mem:/{print $2}')
ram_rounded=$(echo "$ram_mb / 100 * 100" | bc)
check "RAM (rounded to 100)" "$ram_rounded" "$a5"
echo ""

echo -e "${BOLD}  Q6: How many CPU cores does this machine have?${NC}"
echo -ne "  > "
read -r a6
expected6=$(nproc)
check "CPU core count" "$expected6" "$a6"
echo ""

echo -e "${BOLD}  Q7: What is the current timezone?${NC}"
echo -e "  Hint: timedatectl | grep zone"
echo -ne "  > "
read -r a7
expected7=$(timedatectl 2>/dev/null | grep 'Time zone' | awk '{print $3}')
check "timezone" "$expected7" "$a7"
echo ""

echo -e "${BOLD}  Q8: Which package manager is on this system?${NC}"
echo -e "  Options: apt / yum / dnf / pacman"
echo -ne "  > "
read -r a8
expected8="apt"
check "package manager" "$expected8" "${a8,,}"
echo ""

echo ""
echo -e "${CYAN}${BOLD}  ════════════════════════════════════${NC}"
echo -e "${BOLD}  🏆 CHALLENGE 01 SCORE: $score/$total${NC}"
pct=$((score * 100 / total))
echo -e "${BOLD}  Percentage: $pct%${NC}"
if [ "$score" -eq "$total" ]; then
  echo -e "  ${GREEN}🌟 PERFECT SCORE! You're a recon master!${NC}"
elif [ "$score" -ge 6 ]; then
  echo -e "  ${GREEN}🎯 Great job!${NC}"
elif [ "$score" -ge 4 ]; then
  echo -e "  ${YELLOW}💪 Keep practicing!${NC}"
else
  echo -e "  ${RED}📖 Go back and review Day 1-6 exercises.${NC}"
fi
echo -e "${CYAN}${BOLD}  ════════════════════════════════════${NC}"
