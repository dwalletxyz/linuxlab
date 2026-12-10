#!/bin/bash
# ============================================================
# DAY 03 — Permissions & Ownership
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$LAB_DIR/day-03-permissions/workspace"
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
echo "test content" > "$WORK/testfile.txt"
echo "#!/bin/bash" > "$WORK/script.sh"
echo "echo hello" >> "$WORK/script.sh"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║   DAY 03 — Permissions & Ownership   ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  ${YELLOW}Workspace: $WORK${NC}"
echo ""

# TASK 1
echo -e "${BOLD}  TASK 1: Read /etc/passwd permissions${NC}"
echo -e "  Run: ${CYAN}stat -c '%a' /etc/passwd${NC}"
echo -e "  What are the numeric permissions of /etc/passwd?"
echo -ne "  Your answer: "
read -r ans1
expected1=$(stat -c '%a' /etc/passwd)
check "stat /etc/passwd permissions" "$expected1" "$ans1"
echo ""

# TASK 2
echo -e "${BOLD}  TASK 2: Who owns /etc/shadow?${NC}"
echo -e "  Run: ${CYAN}stat -c '%U' /etc/shadow${NC}"
echo -ne "  Your answer: "
read -r ans2
expected2=$(stat -c '%U' /etc/shadow 2>/dev/null || echo "root")
check "/etc/shadow owner" "$expected2" "$ans2"
echo ""

# TASK 3
echo -e "${BOLD}  TASK 3: chmod numeric${NC}"
echo -e "  Run: ${CYAN}chmod 755 $WORK/script.sh && stat -c '%a' $WORK/script.sh${NC}"
echo -e "  What is the numeric permission after chmod 755?"
echo -ne "  Your answer: "
read -r ans3
chmod 755 "$WORK/script.sh"
check "chmod 755 → stat %a" "755" "$ans3"
echo ""

# TASK 4
echo -e "${BOLD}  TASK 4: chmod symbolic${NC}"
echo -e "  Run: ${CYAN}chmod 600 $WORK/testfile.txt && stat -c '%a' $WORK/testfile.txt${NC}"
echo -e "  Numeric permissions after chmod 600?"
echo -ne "  Your answer: "
read -r ans4
chmod 600 "$WORK/testfile.txt"
check "chmod 600 → stat %a" "600" "$ans4"
echo ""

# TASK 5
echo -e "${BOLD}  TASK 5: What does 777 mean?${NC}"
echo -e "  Which permission does '7' represent in octal notation?"
echo -e "  Options: (a) read only  (b) read+write  (c) read+write+execute  (d) execute only"
echo -ne "  Your answer (a/b/c/d): "
read -r ans5
check "777 meaning" "c" "${ans5,,}"
echo ""

# TASK 6
echo -e "${BOLD}  TASK 6: Find SUID files${NC}"
echo -e "  Run: ${CYAN}find /usr/bin -perm -4000 -type f 2>/dev/null | wc -l${NC}"
echo -e "  How many SUID files in /usr/bin?"
echo -ne "  Your answer: "
read -r ans6
expected6=$(find /usr/bin -perm -4000 -type f 2>/dev/null | wc -l)
check "SUID count in /usr/bin" "$expected6" "$ans6"
echo ""

# TASK 7
echo -e "${BOLD}  TASK 7: Check if file is executable${NC}"
echo -e "  Run: ${CYAN}[ -x $WORK/script.sh ] && echo 'yes' || echo 'no'${NC}"
echo -e "  Is script.sh executable after chmod 755?"
echo -ne "  Your answer (yes/no): "
read -r ans7
result7=$([ -x "$WORK/script.sh" ] && echo "yes" || echo "no")
check "-x test after chmod 755" "yes" "${ans7,,}"
echo ""

# TASK 8
echo -e "${BOLD}  TASK 8: ls -l permission string${NC}"
echo -e "  Run: ${CYAN}ls -l $WORK/script.sh | awk '{print \$1}'${NC}"
echo -e "  What is the permission string? (e.g. -rwxr-xr-x)"
echo -ne "  Your answer: "
read -r ans8
expected8=$(ls -l "$WORK/script.sh" | awk '{print $1}')
check "ls -l permission string" "$expected8" "$ans8"
echo ""

# TASK 9
echo -e "${BOLD}  TASK 9: umask value${NC}"
echo -e "  Run: ${CYAN}umask${NC}"
echo -e "  What is your current umask?"
echo -ne "  Your answer: "
read -r ans9
expected9=$(umask)
check "umask value" "$expected9" "$ans9"
echo ""

# TASK 10
echo -e "${BOLD}  TASK 10: What permission does chmod 644 set?${NC}"
echo -e "  For chmod 644, the OWNER has which permissions?"
echo -e "  Options: (a) read only  (b) read+write  (c) read+write+execute"
echo -ne "  Your answer (a/b/c): "
read -r ans10
check "chmod 644 owner permissions" "b" "${ans10,,}"
echo ""

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 03 RESULTS: $score/10${NC}"
[ "$score" -ge 8 ] && echo -e "  ${GREEN}🏆 Excellent!${NC}"
[ "$score" -ge 5 ] && [ "$score" -lt 8 ] && echo -e "  ${YELLOW}👍 Good! Review missed tasks.${NC}"
[ "$score" -lt 5 ] && echo -e "  ${RED}📖 Review the permissions section.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-03']['score']=$score
p['days']['day-03']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
