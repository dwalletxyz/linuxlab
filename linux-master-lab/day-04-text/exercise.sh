#!/bin/bash
# ============================================================
# DAY 04 — Text Processing
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$LAB_DIR/day-04-text/workspace"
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

# Setup sample data
rm -rf "$WORK" && mkdir -p "$WORK"
cat > "$WORK/users.txt" << 'EOF'
alice:1001:admin
bob:1002:user
charlie:1003:user
diana:1004:admin
eve:1005:user
EOF

cat > "$WORK/access.log" << 'EOF'
192.168.1.10 GET /login 200
192.168.1.11 POST /login 401
192.168.1.10 GET /dashboard 200
192.168.1.12 GET /login 200
192.168.1.11 POST /login 401
192.168.1.11 POST /login 401
192.168.1.13 GET /admin 403
EOF

cat > "$WORK/numbers.txt" << 'EOF'
42
17
8
99
3
55
21
EOF

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║      DAY 04 — Text Processing        ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  ${YELLOW}Workspace: $WORK${NC}"
echo -e "  ${YELLOW}Files: users.txt, access.log, numbers.txt${NC}"
echo ""

# TASK 1
echo -e "${BOLD}  TASK 1: Extract usernames${NC}"
echo -e "  Run: ${CYAN}cut -d: -f1 $WORK/users.txt${NC}"
echo -e "  How many usernames are listed?"
echo -ne "  Your answer: "
read -r ans1
expected1=$(cut -d: -f1 "$WORK/users.txt" | wc -l)
check "cut -d: -f1 | wc -l" "$expected1" "$ans1"
echo ""

# TASK 2
echo -e "${BOLD}  TASK 2: grep for admins${NC}"
echo -e "  Run: ${CYAN}grep 'admin' $WORK/users.txt | wc -l${NC}"
echo -e "  How many admin users?"
echo -ne "  Your answer: "
read -r ans2
expected2=$(grep 'admin' "$WORK/users.txt" | wc -l)
check "grep admin count" "$expected2" "$ans2"
echo ""

# TASK 3
echo -e "${BOLD}  TASK 3: awk — print second column${NC}"
echo -e "  Run: ${CYAN}awk -F: '{print \$2}' $WORK/users.txt | tail -1${NC}"
echo -e "  What is the last UID?"
echo -ne "  Your answer: "
read -r ans3
expected3=$(awk -F: '{print $2}' "$WORK/users.txt" | tail -1)
check "last UID from awk" "$expected3" "$ans3"
echo ""

# TASK 4
echo -e "${BOLD}  TASK 4: sed replace${NC}"
echo -e "  Run: ${CYAN}sed 's/user/regular/g' $WORK/users.txt | grep 'regular' | wc -l${NC}"
echo -e "  How many lines contain 'regular' after the substitution?"
echo -ne "  Your answer: "
read -r ans4
expected4=$(sed 's/user/regular/g' "$WORK/users.txt" | grep 'regular' | wc -l)
check "sed replace count" "$expected4" "$ans4"
echo ""

# TASK 5
echo -e "${BOLD}  TASK 5: Count 401 responses in access.log${NC}"
echo -e "  Run: ${CYAN}grep '401' $WORK/access.log | wc -l${NC}"
echo -e "  How many 401 responses?"
echo -ne "  Your answer: "
read -r ans5
expected5=$(grep '401' "$WORK/access.log" | wc -l)
check "grep 401 count" "$expected5" "$ans5"
echo ""

# TASK 6
echo -e "${BOLD}  TASK 6: Sort and unique IPs${NC}"
echo -e "  Run: ${CYAN}awk '{print \$1}' $WORK/access.log | sort -u | wc -l${NC}"
echo -e "  How many unique IPs?"
echo -ne "  Your answer: "
read -r ans6
expected6=$(awk '{print $1}' "$WORK/access.log" | sort -u | wc -l)
check "unique IPs count" "$expected6" "$ans6"
echo ""

# TASK 7
echo -e "${BOLD}  TASK 7: Sort numbers${NC}"
echo -e "  Run: ${CYAN}sort -n $WORK/numbers.txt | head -1${NC}"
echo -e "  What is the smallest number?"
echo -ne "  Your answer: "
read -r ans7
expected7=$(sort -n "$WORK/numbers.txt" | head -1)
check "smallest number" "$expected7" "$ans7"
echo ""

# TASK 8
echo -e "${BOLD}  TASK 8: Sum numbers with awk${NC}"
echo -e "  Run: ${CYAN}awk '{sum+=\$1} END{print sum}' $WORK/numbers.txt${NC}"
echo -e "  What is the total sum?"
echo -ne "  Your answer: "
read -r ans8
expected8=$(awk '{sum+=$1} END{print sum}' "$WORK/numbers.txt")
check "awk sum" "$expected8" "$ans8"
echo ""

# TASK 9
echo -e "${BOLD}  TASK 9: tr — uppercase${NC}"
echo -e "  Run: ${CYAN}echo 'kali linux' | tr 'a-z' 'A-Z'${NC}"
echo -e "  What is the output?"
echo -ne "  Your answer: "
read -r ans9
check "tr lowercase to uppercase" "KALI LINUX" "$ans9"
echo ""

# TASK 10
echo -e "${BOLD}  TASK 10: Most failed login IP${NC}"
echo -e "  Run: ${CYAN}grep '401' $WORK/access.log | awk '{print \$1}' | sort | uniq -c | sort -rn | head -1 | awk '{print \$2}'${NC}"
echo -e "  Which IP had the most 401 failures?"
echo -ne "  Your answer: "
read -r ans10
expected10=$(grep '401' "$WORK/access.log" | awk '{print $1}' | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')
check "most failed IP" "$expected10" "$ans10"
echo ""

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 04 RESULTS: $score/10${NC}"
[ "$score" -ge 8 ] && echo -e "  ${GREEN}🏆 Excellent!${NC}"
[ "$score" -ge 5 ] && [ "$score" -lt 8 ] && echo -e "  ${YELLOW}👍 Good! Review missed tasks.${NC}"
[ "$score" -lt 5 ] && echo -e "  ${RED}📖 Review the text processing section.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-04']['score']=$score
p['days']['day-04']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
