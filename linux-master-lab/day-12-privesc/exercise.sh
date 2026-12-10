#!/bin/bash
# ============================================================
# DAY 12 — Privilege Escalation Recon
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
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

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║   DAY 12 — Priv Esc Recon (Kali)     ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  ${YELLOW}⚠️  This is recon practice — read-only commands only${NC}"
echo ""

# TASK 1
echo -e "${BOLD}  TASK 1: Check current user and ID${NC}"
echo -e "  Run: ${CYAN}id | awk -F'=' '{print \$2}' | cut -d'(' -f2 | cut -d')' -f1${NC}"
echo -e "  What is your username from id output?"
echo -ne "  Your answer: "
read -r ans1
expected1=$(id | awk -F'=' '{print $2}' | cut -d'(' -f2 | cut -d')' -f1)
check "username from id" "$expected1" "$ans1"
echo ""

# TASK 2
echo -e "${BOLD}  TASK 2: Check sudo permissions${NC}"
echo -e "  Run: ${CYAN}sudo -l 2>/dev/null | grep -c 'NOPASSWD' || echo 0${NC}"
echo -e "  How many NOPASSWD sudo rules do you have?"
echo -ne "  Your answer: "
read -r ans2
expected2=$(sudo -l 2>/dev/null | grep -c 'NOPASSWD' || echo 0)
check "NOPASSWD sudo rules" "$expected2" "$ans2"
echo ""

# TASK 3
echo -e "${BOLD}  TASK 3: Kernel version${NC}"
echo -e "  Run: ${CYAN}uname -r${NC}"
echo -e "  What is your kernel version?"
echo -ne "  Your answer: "
read -r ans3
expected3=$(uname -r)
check "kernel version" "$expected3" "$ans3"
echo ""

# TASK 4
echo -e "${BOLD}  TASK 4: Count SUID binaries${NC}"
echo -e "  Run: ${CYAN}find / -perm -4000 -type f 2>/dev/null | wc -l${NC}"
echo -e "  How many SUID files on the system?"
echo -ne "  Your answer: "
read -r ans4
expected4=$(find / -perm -4000 -type f 2>/dev/null | wc -l)
check "SUID file count" "$expected4" "$ans4"
echo ""

# TASK 5
echo -e "${BOLD}  TASK 5: Check /etc/passwd writability${NC}"
echo -e "  Run: ${CYAN}[ -w /etc/passwd ] && echo 'writable' || echo 'not writable'${NC}"
echo -ne "  Your answer: "
read -r ans5
result5=$([ -w /etc/passwd ] && echo 'writable' || echo 'not writable')
check "/etc/passwd write check" "$result5" "$ans5"
echo ""

# TASK 6
echo -e "${BOLD}  TASK 6: Check cron jobs${NC}"
echo -e "  Run: ${CYAN}ls /etc/cron.d/ | wc -l${NC}"
echo -e "  How many files in /etc/cron.d/?"
echo -ne "  Your answer: "
read -r ans6
expected6=$(ls /etc/cron.d/ 2>/dev/null | wc -l)
check "/etc/cron.d count" "$expected6" "$ans6"
echo ""

# TASK 7
echo -e "${BOLD}  TASK 7: Capabilities${NC}"
echo -e "  Run: ${CYAN}getcap -r /usr/bin/ 2>/dev/null | wc -l${NC}"
echo -e "  How many capabilities set in /usr/bin/?"
echo -ne "  Your answer: "
read -r ans7
expected7=$(getcap -r /usr/bin/ 2>/dev/null | wc -l)
check "capabilities count" "$expected7" "$ans7"
echo ""

# TASK 8
echo -e "${BOLD}  TASK 8: Check for docker group${NC}"
echo -e "  Run: ${CYAN}groups | grep -c docker || echo 0${NC}"
echo -e "  Are you in the docker group? (yes/no)"
echo -ne "  Your answer: "
read -r ans8
result8=$(groups | grep -c docker 2>/dev/null || echo 0)
check "docker group member" "$([ $result8 -gt 0 ] && echo 'yes' || echo 'no')" "${ans8,,}"
echo ""

# TASK 9
echo -e "${BOLD}  TASK 9: Which SUID binary is most useful for priv esc?${NC}"
echo -e "  Options: (a) /usr/bin/ls  (b) /usr/bin/find  (c) /usr/bin/ping  (d) /usr/bin/cat"
echo -e "  Hint: Check https://gtfobins.github.io"
echo -ne "  Your answer (a/b/c/d): "
read -r ans9
check "find is best for priv esc via SUID" "b" "${ans9,,}"
echo ""

# TASK 10
echo -e "${BOLD}  TASK 10: World-writable dirs${NC}"
echo -e "  Run: ${CYAN}find /tmp /var/tmp -writable -type d 2>/dev/null | wc -l${NC}"
echo -e "  How many world-writable dirs in /tmp and /var/tmp?"
echo -ne "  Your answer: "
read -r ans10
expected10=$(find /tmp /var/tmp -writable -type d 2>/dev/null | wc -l)
check "world-writable dirs" "$expected10" "$ans10"
echo ""

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 12 RESULTS: $score/10${NC}"
[ "$score" -ge 8 ] && echo -e "  ${GREEN}🏆 Excellent! You think like a pentester!${NC}"
[ "$score" -ge 5 ] && [ "$score" -lt 8 ] && echo -e "  ${YELLOW}👍 Good! Practice more priv esc recon.${NC}"
[ "$score" -lt 5 ] && echo -e "  ${RED}📖 Review the privilege escalation section.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-12']['score']=$score
p['days']['day-12']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
