#!/bin/bash
# ============================================================
# DAY 02 — File Operations
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$LAB_DIR/day-02-files/workspace"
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

# Setup workspace
rm -rf "$WORK" && mkdir -p "$WORK"
echo "Hello World" > "$WORK/hello.txt"
echo "Linux is powerful" >> "$WORK/hello.txt"
echo "Kali Linux" >> "$WORK/hello.txt"
mkdir -p "$WORK/subdir"
echo "secret data" > "$WORK/subdir/secret.txt"
for i in 1 2 3 4 5; do echo "line $i" > "$WORK/file$i.txt"; done

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║      DAY 02 — File Operations        ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  ${YELLOW}Workspace: $WORK${NC}"
echo -e "  ${YELLOW}Navigate there first: cd $WORK${NC}"
echo ""

# TASK 1
echo -e "${BOLD}  TASK 1: Count lines in hello.txt${NC}"
echo -e "  Run: ${CYAN}wc -l $WORK/hello.txt${NC}"
echo -e "  How many lines? (just the number)"
echo -ne "  Your answer: "
read -r ans1
check "wc -l hello.txt" "3" "$ans1"
echo ""

# TASK 2
echo -e "${BOLD}  TASK 2: First line of hello.txt${NC}"
echo -e "  Run: ${CYAN}head -1 $WORK/hello.txt${NC}"
echo -ne "  Your answer: "
read -r ans2
check "head -1 hello.txt" "Hello World" "$ans2"
echo ""

# TASK 3
echo -e "${BOLD}  TASK 3: Last line of hello.txt${NC}"
echo -e "  Run: ${CYAN}tail -1 $WORK/hello.txt${NC}"
echo -ne "  Your answer: "
read -r ans3
check "tail -1 hello.txt" "Kali Linux" "$ans3"
echo ""

# TASK 4
echo -e "${BOLD}  TASK 4: Copy and verify${NC}"
echo -e "  Run: ${CYAN}cp $WORK/hello.txt $WORK/hello_backup.txt${NC}"
echo -e "  Then run: ${CYAN}diff $WORK/hello.txt $WORK/hello_backup.txt${NC}"
echo -e "  How many lines does diff output? (0 if identical)"
echo -ne "  Your answer: "
cp "$WORK/hello.txt" "$WORK/hello_backup.txt"
diff_out=$(diff "$WORK/hello.txt" "$WORK/hello_backup.txt" | wc -l)
check "diff identical files = 0 lines" "0" "$ans4"
read -r ans4
check "diff hello.txt hello_backup.txt" "$diff_out" "$ans4"
echo ""

# TASK 5
echo -e "${BOLD}  TASK 5: File size in bytes${NC}"
echo -e "  Run: ${CYAN}wc -c $WORK/hello.txt${NC}"
echo -e "  How many bytes? (just the number)"
echo -ne "  Your answer: "
read -r ans5
expected5=$(wc -c < "$WORK/hello.txt")
check "wc -c hello.txt" "$expected5" "$ans5"
echo ""

# TASK 6
echo -e "${BOLD}  TASK 6: Hex dump first line${NC}"
echo -e "  Run: ${CYAN}xxd $WORK/hello.txt | head -2${NC}"
echo -e "  Does the hex output start with '0000'? (yes/no)"
echo -ne "  Your answer: "
read -r ans6
check "xxd output starts with 0000" "yes" "${ans6,,}"
echo ""

# TASK 7
echo -e "${BOLD}  TASK 7: Count files in workspace${NC}"
echo -e "  Run: ${CYAN}ls $WORK/*.txt | wc -l${NC}"
echo -e "  How many .txt files in workspace (not subdir)?"
echo -ne "  Your answer: "
read -r ans7
expected7=$(ls "$WORK"/*.txt 2>/dev/null | wc -l)
check "count .txt files" "$expected7" "$ans7"
echo ""

# TASK 8
echo -e "${BOLD}  TASK 8: Reverse a file${NC}"
echo -e "  Run: ${CYAN}tac $WORK/hello.txt | head -1${NC}"
echo -e "  What is the first line of reversed hello.txt?"
echo -ne "  Your answer: "
read -r ans8
check "tac hello.txt first line" "Kali Linux" "$ans8"
echo ""

# TASK 9
echo -e "${BOLD}  TASK 9: Strings in a binary${NC}"
echo -e "  Run: ${CYAN}strings /bin/ls | grep -c 'GNU'${NC}"
echo -e "  How many times does 'GNU' appear in /bin/ls strings?"
echo -ne "  Your answer: "
read -r ans9
expected9=$(strings /bin/ls | grep -c 'GNU')
check "strings /bin/ls | grep -c GNU" "$expected9" "$ans9"
echo ""

# TASK 10
echo -e "${BOLD}  TASK 10: Create and verify a symlink${NC}"
echo -e "  Run: ${CYAN}ln -s $WORK/hello.txt $WORK/link.txt && file $WORK/link.txt${NC}"
echo -e "  Does 'file link.txt' output contain 'symbolic link'? (yes/no)"
echo -ne "  Your answer: "
read -r ans10
ln -s "$WORK/hello.txt" "$WORK/link.txt" 2>/dev/null
result10=$(file "$WORK/link.txt" | grep -c "symbolic link")
[ "$result10" -gt 0 ] && got10="yes" || got10="no"
check "symlink detection" "yes" "${ans10,,}"
echo ""

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 DAY 02 RESULTS: $score/10${NC}"
[ "$score" -ge 8 ] && echo -e "  ${GREEN}🏆 Excellent!${NC}"
[ "$score" -ge 5 ] && [ "$score" -lt 8 ] && echo -e "  ${YELLOW}👍 Good! Review missed tasks.${NC}"
[ "$score" -lt 5 ] && echo -e "  ${RED}📖 Review file operations section.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"

python3 -c "
import json
with open('$LAB_DIR/progress.json') as f: p=json.load(f)
p['days']['day-02']['score']=$score
p['days']['day-02']['status']='completed' if $score>=5 else 'attempted'
import datetime; p['last_active']=str(datetime.date.today())
with open('$LAB_DIR/progress.json','w') as f: json.dump(p,f,indent=2)
" 2>/dev/null
