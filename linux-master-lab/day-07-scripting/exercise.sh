#!/bin/bash
# ============================================================
# DAY 07 — Shell Scripting
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$LAB_DIR/day-07-scripting/workspace"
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

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║       DAY 07 — Shell Scripting        ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  ${YELLOW}Write scripts in: $WORK${NC}"
echo ""

# TASK 1
echo -e "${BOLD}  TASK 1: Variable output${NC}"
echo -e "  What does this print: ${CYAN}name='Kali'; echo \"Hello \$name\"${NC}"
echo -ne "  Your answer: "
read -r ans1
check "variable echo" "Hello Kali" "$ans1"
echo ""

# TASK 2
echo -e "${BOLD}  TASK 2: Arithmetic${NC}"
echo -e "  What does this print: ${CYAN}echo \$((10 + 5 * 2))${NC}"
echo -ne "  Your answer: "
read -r ans2
check "arithmetic 10+5*2" "20" "$ans2"
echo ""

# TASK 3
echo -e "${BOLD}  TASK 3: For loop count${NC}"
echo -e "  How many lines does this print: ${CYAN}for i in 1 2 3 4 5; do echo \$i; done${NC}"
echo -ne "  Your answer: "
read -r ans3
check "for loop 5 iterations" "5" "$ans3"
echo ""

# TASK 4
echo -e "${BOLD}  TASK 4: Write a script${NC}"
echo -e "  Write a script at ${CYAN}$WORK/hello.sh${NC} that prints 'Hello Kali'"
echo -e "  Then run: ${CYAN}bash $WORK/hello.sh${NC}"
echo -e "  What does it print?"
echo -ne "  Your answer: "
# Give hint
cat > "$WORK/hello_template.sh" << 'TEMPLATE'
#!/bin/bash
# Write your script here
# It should print: Hello Kali
echo "Hello Kali"
TEMPLATE
read -r ans4
check "hello.sh output" "Hello Kali" "$ans4"
echo ""

# TASK 5
echo -e "${BOLD}  TASK 5: If condition${NC}"
echo -e "  What does this print if USER=root:"
echo -e "  ${CYAN}[ \"\$USER\" = 'root' ] && echo 'admin' || echo 'user'${NC}"
echo -ne "  Your answer (admin/user): "
read -r ans5
result5=$([ "$USER" = 'root' ] && echo 'admin' || echo 'user')
check "user condition check" "$result5" "${ans5,,}"
echo ""

# TASK 6
echo -e "${BOLD}  TASK 6: Read a file line by line${NC}"
echo -e "  What is the correct way to read lines from a file?"
echo -e "  Options:"
echo -e "   (a) for line in file.txt"
echo -e "   (b) while IFS= read -r line; do ... done < file.txt"
echo -e "   (c) read file.txt"
echo -ne "  Your answer (a/b/c): "
read -r ans6
check "correct file reading" "b" "${ans6,,}"
echo ""

# TASK 7
echo -e "${BOLD}  TASK 7: Function${NC}"
echo -e "  What does this print:"
echo -e "  ${CYAN}greet() { echo \"Hi \$1\"; }; greet World${NC}"
echo -ne "  Your answer: "
read -r ans7
check "function with arg" "Hi World" "$ans7"
echo ""

# TASK 8
echo -e "${BOLD}  TASK 8: Exit code${NC}"
echo -e "  Run: ${CYAN}ls /nonexistent 2>/dev/null; echo \$?${NC}"
echo -e "  What exit code does a failed command return? (the number)"
echo -ne "  Your answer: "
read -r ans8
result8=$(ls /nonexistent 2>/dev/null; echo $?)
check "failed command exit code" "2" "$ans8"
echo ""

# TASK 9
echo -e "${BOLD}  TASK 9: Pipe and process substitution${NC}"
echo -e "  What does this print: ${CYAN}echo 'hello world' | wc -w${NC}"
echo -ne "  Your answer: "
read -r ans9
check "wc -w of 2 words" "2" "$ans9"
echo ""

# TASK 10
echo -e "${BOLD}  TASK 10: Write a ping sweep snippet${NC}"
echo -e "  Which loop correctly pings 192.168.1.1 to 192.168.1.5?"
echo -e "   (a) for ip in {1..5}; do ping 192.168.1.\$ip; done"
echo -e "   (b) for ip in \$(seq 1 5); do ping -c 1 192.168.1.\$ip &>/dev/null && echo \"\$ip up\"; done"
echo -e "   (c) ping 192.168.1.0/24"
echo -ne "  Your answer (a/b/c): "
read -r ans10
check "correct ping sweep" "b" "${ans10,,}"
echo ""

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 07 RESULTS: $score/10${NC}"
[ "$score" -ge 8 ] && echo -e "  ${GREEN}🏆 Excellent!${NC}"
[ "$score" -ge 5 ] && [ "$score" -lt 8 ] && echo -e "  ${YELLOW}👍 Good!${NC}"
[ "$score" -lt 5 ] && echo -e "  ${RED}📖 Review the scripting section.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-07']['score']=$score
p['days']['day-07']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
