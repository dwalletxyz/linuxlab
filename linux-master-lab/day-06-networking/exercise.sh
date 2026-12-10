#!/bin/bash
# ============================================================
# DAY 06 — Networking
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
echo "  ║         DAY 06 — Networking          ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

# TASK 1
echo -e "${BOLD}  TASK 1: Your hostname${NC}"
echo -e "  Run: ${CYAN}hostname${NC}"
echo -ne "  Your answer: "
read -r ans1
expected1=$(hostname)
check "hostname" "$expected1" "$ans1"
echo ""

# TASK 2
echo -e "${BOLD}  TASK 2: Loopback IP address${NC}"
echo -e "  Run: ${CYAN}ip a show lo | grep 'inet ' | awk '{print \$2}' | cut -d/ -f1${NC}"
echo -e "  What is the loopback IP?"
echo -ne "  Your answer: "
read -r ans2
check "loopback IP" "127.0.0.1" "$ans2"
echo ""

# TASK 3
echo -e "${BOLD}  TASK 3: DNS lookup${NC}"
echo -e "  Run: ${CYAN}dig +short google.com | head -1${NC}"
echo -e "  Does google.com resolve? (yes/no)"
echo -ne "  Your answer: "
read -r ans3
result3=$(dig +short google.com | head -1)
check "google.com resolves" "yes" "$([ -n "$result3" ] && echo 'yes' || echo 'no')"
echo ""

# TASK 4
echo -e "${BOLD}  TASK 4: Default gateway${NC}"
echo -e "  Run: ${CYAN}ip r | grep default | awk '{print \$3}'${NC}"
echo -e "  What is your default gateway IP?"
echo -ne "  Your answer: "
read -r ans4
expected4=$(ip r | grep default | awk '{print $3}' | head -1)
check "default gateway" "$expected4" "$ans4"
echo ""

# TASK 5
echo -e "${BOLD}  TASK 5: Count listening ports${NC}"
echo -e "  Run: ${CYAN}ss -tnl | grep LISTEN | wc -l${NC}"
echo -e "  How many TCP ports are listening?"
echo -ne "  Your answer: "
read -r ans5
expected5=$(ss -tnl | grep LISTEN | wc -l)
check "listening TCP ports" "$expected5" "$ans5"
echo ""

# TASK 6
echo -e "${BOLD}  TASK 6: Ping localhost${NC}"
echo -e "  Run: ${CYAN}ping -c 1 127.0.0.1 | grep 'packets transmitted' | awk '{print \$4}'${NC}"
echo -e "  How many packets received?"
echo -ne "  Your answer: "
read -r ans6
expected6=$(ping -c 1 127.0.0.1 | grep 'packets transmitted' | awk '{print $4}')
check "ping localhost received" "$expected6" "$ans6"
echo ""

# TASK 7
echo -e "${BOLD}  TASK 7: Reverse DNS${NC}"
echo -e "  Run: ${CYAN}dig +short -x 8.8.8.8${NC}"
echo -e "  Does it contain 'google'? (yes/no)"
echo -ne "  Your answer: "
read -r ans7
result7=$(dig +short -x 8.8.8.8 | grep -ic 'google')
check "reverse DNS 8.8.8.8 = google" "yes" "$([ $result7 -gt 0 ] && echo 'yes' || echo 'no')"
echo ""

# TASK 8
echo -e "${BOLD}  TASK 8: ARP cache${NC}"
echo -e "  Run: ${CYAN}arp -a | wc -l${NC}"
echo -e "  How many entries in the ARP cache?"
echo -ne "  Your answer: "
read -r ans8
expected8=$(arp -a 2>/dev/null | wc -l)
check "ARP cache entries" "$expected8" "$ans8"
echo ""

# TASK 9
echo -e "${BOLD}  TASK 9: What port does SSH use by default?${NC}"
echo -ne "  Your answer: "
read -r ans9
check "SSH default port" "22" "$ans9"
echo ""

# TASK 10
echo -e "${BOLD}  TASK 10: What port does HTTPS use?${NC}"
echo -ne "  Your answer: "
read -r ans10
check "HTTPS default port" "443" "$ans10"
echo ""

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 06 RESULTS: $score/10${NC}"
[ "$score" -ge 8 ] && echo -e "  ${GREEN}🏆 Excellent!${NC}"
[ "$score" -ge 5 ] && [ "$score" -lt 8 ] && echo -e "  ${YELLOW}👍 Good!${NC}"
[ "$score" -lt 5 ] && echo -e "  ${RED}📖 Review the networking section.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-06']['score']=$score
p['days']['day-06']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
