#!/bin/bash
# ============================================================
# DAY 05 — Process Management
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
echo "  ║     DAY 05 — Process Management      ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

# TASK 1
echo -e "${BOLD}  TASK 1: Your current PID${NC}"
echo -e "  Run: ${CYAN}echo \$\$${NC}"
echo -e "  What is your current shell PID?"
echo -ne "  Your answer: "
read -r ans1
check "current shell PID" "$$" "$ans1"
echo ""

# TASK 2
echo -e "${BOLD}  TASK 2: Count running processes${NC}"
echo -e "  Run: ${CYAN}ps aux | wc -l${NC}"
echo -e "  How many total lines (processes + header)?"
echo -ne "  Your answer: "
read -r ans2
expected2=$(ps aux | wc -l)
check "ps aux line count" "$expected2" "$ans2"
echo ""

# TASK 3
echo -e "${BOLD}  TASK 3: Find init/systemd PID${NC}"
echo -e "  Run: ${CYAN}ps -p 1 -o comm=${NC}"
echo -e "  What is the name of PID 1?"
echo -ne "  Your answer: "
read -r ans3
expected3=$(ps -p 1 -o comm= 2>/dev/null | tr -d ' ')
check "PID 1 name" "$expected3" "$ans3"
echo ""

# TASK 4
echo -e "${BOLD}  TASK 4: Start a background job${NC}"
echo -e "  Run: ${CYAN}sleep 60 &${NC}"
echo -e "  Then: ${CYAN}jobs | wc -l${NC}"
echo -e "  How many background jobs now?"
echo -ne "  Your answer: "
sleep 60 &
SLEEP_PID=$!
read -r ans4
jobs_count=$(jobs | wc -l)
check "background jobs count >=1" "1" "$([ $jobs_count -ge 1 ] && echo 1 || echo 0)"
# cleanup
kill $SLEEP_PID 2>/dev/null
echo ""

# TASK 5
echo -e "${BOLD}  TASK 5: lsof — open files${NC}"
echo -e "  Run: ${CYAN}lsof -p \$\$ | wc -l${NC}"
echo -e "  How many files does your current shell have open? (just answer 'more than 5' or the number)"
echo -ne "  Your answer: "
read -r ans5
lsof_count=$(lsof -p $$ 2>/dev/null | wc -l)
check "lsof count > 0" "yes" "$([ $lsof_count -gt 0 ] && echo 'yes' || echo 'no')"
echo ""

# TASK 6
echo -e "${BOLD}  TASK 6: pgrep — find sshd${NC}"
echo -e "  Run: ${CYAN}pgrep -c sshd 2>/dev/null; echo \$?${NC}"
echo -e "  Is sshd running? (yes/no)"
echo -ne "  Your answer: "
read -r ans6
sshd_running=$(pgrep sshd &>/dev/null && echo "yes" || echo "no")
check "sshd running check" "$sshd_running" "${ans6,,}"
echo ""

# TASK 7
echo -e "${BOLD}  TASK 7: Process with most memory${NC}"
echo -e "  Run: ${CYAN}ps aux --sort=-%mem | awk 'NR==2{print \$11}' | xargs basename${NC}"
echo -e "  What process uses the most memory? (just the command name)"
echo -ne "  Your answer: "
read -r ans7
expected7=$(ps aux --sort=-%mem | awk 'NR==2{print $11}' | xargs basename 2>/dev/null)
check "top memory process" "$expected7" "$ans7"
echo ""

# TASK 8
echo -e "${BOLD}  TASK 8: uptime load average${NC}"
echo -e "  Run: ${CYAN}uptime | awk -F'load average:' '{print \$2}' | cut -d, -f1 | tr -d ' '${NC}"
echo -e "  What is the 1-minute load average?"
echo -ne "  Your answer: "
read -r ans8
expected8=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f1 | tr -d ' ')
check "1-min load average" "$expected8" "$ans8"
echo ""

# TASK 9
echo -e "${BOLD}  TASK 9: Which command does kill send by default?${NC}"
echo -e "  Options: (a) SIGKILL (b) SIGTERM (c) SIGHUP (d) SIGSTOP"
echo -ne "  Your answer (a/b/c/d): "
read -r ans9
check "default kill signal" "b" "${ans9,,}"
echo ""

# TASK 10
echo -e "${BOLD}  TASK 10: strace — count syscalls${NC}"
echo -e "  Run: ${CYAN}strace -c ls /tmp 2>&1 | grep 'calls' | wc -l${NC}"
echo -e "  Does strace output include 'calls'? (yes/no)"
echo -ne "  Your answer: "
read -r ans10
result10=$(strace -c ls /tmp 2>&1 | grep -c 'calls')
check "strace calls present" "yes" "$([ $result10 -gt 0 ] && echo 'yes' || echo 'no')"
echo ""

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 05 RESULTS: $score/10${NC}"
[ "$score" -ge 8 ] && echo -e "  ${GREEN}🏆 Excellent!${NC}"
[ "$score" -ge 5 ] && [ "$score" -lt 8 ] && echo -e "  ${YELLOW}👍 Good!${NC}"
[ "$score" -lt 5 ] && echo -e "  ${RED}📖 Review process management section.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-05']['score']=$score
p['days']['day-05']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
