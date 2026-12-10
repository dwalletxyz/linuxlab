#!/bin/bash
# ============================================================
# DAY 02 — File Operations
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
WORK="$LAB_DIR/day-02-files/workspace"
score=0; total=10

# Setup workspace
rm -rf "$WORK" && mkdir -p "$WORK"
echo "Hello World"       >  "$WORK/hello.txt"
echo "Linux is powerful" >> "$WORK/hello.txt"
echo "Kali Linux"        >> "$WORK/hello.txt"
mkdir -p "$WORK/subdir"
echo "secret data" > "$WORK/subdir/secret.txt"
for i in 1 2 3 4 5; do echo "line $i" > "$WORK/file$i.txt"; done

day_header "02" "File Operations"
echo -e "  ${DIM}Workspace prepared at: $WORK${NC}\n"

# ── TASK 1 ───────────────────────────────────────────────────
exp1=$(wc -l < "$WORK/hello.txt")
ans=$(ask_task 1 "Count lines in a file" \
  "wc -l $WORK/hello.txt" \
  "wc = word count. The -l flag counts lines. hello.txt has 3 lines — your answer should be a number." \
  "$exp1")
check_answer "wc -l hello.txt" "$exp1" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
ans=$(ask_task 2 "Read first line of file" \
  "head -1 $WORK/hello.txt" \
  "head shows the top of a file. -1 means just the FIRST line. Type what it prints." \
  "Hello World")
check_answer "head -1 hello.txt" "Hello World" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
ans=$(ask_task 3 "Read last line of file" \
  "tail -1 $WORK/hello.txt" \
  "tail shows the bottom of a file. -1 means only the LAST line." \
  "Kali Linux")
check_answer "tail -1 hello.txt" "Kali Linux" "$ans" score

# ── TASK 4 ───────────────────────────────────────────────────
cp "$WORK/hello.txt" "$WORK/hello_backup.txt"
exp4=$(diff "$WORK/hello.txt" "$WORK/hello_backup.txt" | wc -l)
ans=$(ask_task 4 "Compare two identical files" \
  "diff $WORK/hello.txt $WORK/hello_backup.txt | wc -l" \
  "diff shows differences between files. If files are IDENTICAL, it prints nothing. wc -l would then be 0." \
  "0")
check_answer "diff identical files = 0" "0" "$ans" score

# ── TASK 5 ───────────────────────────────────────────────────
exp5=$(wc -c < "$WORK/hello.txt")
ans=$(ask_task 5 "Count bytes in a file" \
  "wc -c $WORK/hello.txt" \
  "wc -c counts BYTES (characters). Each letter = 1 byte, each newline = 1 byte too. Type just the number." \
  "$exp5")
check_answer "wc -c hello.txt" "$exp5" "$ans" score

# ── TASK 6 ───────────────────────────────────────────────────
exp6=$(xxd "$WORK/hello.txt" | head -1 | awk '{print $1}')
ans=$(ask_task 6 "Hex dump — first address" \
  "xxd $WORK/hello.txt | head -1" \
  "xxd shows file content in hex. The first column is the OFFSET address. It always starts at 00000000." \
  "00000000:")
# flexible — check if starts with 0000
if echo "$ans" | grep -q "^0000"; then
  echo -e "  ${GREEN}✅ CORRECT! Well done!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  echo -e "  ${RED}❌ Not quite — the first offset should start with 00000000:${NC}"
fi
echo ""

# ── TASK 7 ───────────────────────────────────────────────────
exp7=$(ls "$WORK"/*.txt 2>/dev/null | wc -l)
ans=$(ask_task 7 "Count .txt files in workspace" \
  "ls $WORK/*.txt | wc -l" \
  "ls with *.txt lists only .txt files. wc -l counts how many. There are 7 (hello.txt + hello_backup.txt + file1-5.txt)." \
  "$exp7")
check_answer "count .txt files" "$exp7" "$ans" score

# ── TASK 8 ───────────────────────────────────────────────────
ans=$(ask_task 8 "Reverse file contents" \
  "tac $WORK/hello.txt | head -1" \
  "tac is cat spelled backwards — it prints file lines in REVERSE order. The last line becomes first." \
  "Kali Linux")
check_answer "tac first line" "Kali Linux" "$ans" score

# ── TASK 9 ───────────────────────────────────────────────────
exp9=$(strings /bin/ls | grep -c 'GNU')
ans=$(ask_task 9 "Extract strings from binary" \
  "strings /bin/ls | grep -c 'GNU'" \
  "strings extracts human-readable text from binaries. grep -c counts matching lines. Answer is a number." \
  "$exp9")
check_answer "strings /bin/ls grep GNU" "$exp9" "$ans" score

# ── TASK 10 ──────────────────────────────────────────────────
ln -sf "$WORK/hello.txt" "$WORK/link.txt" 2>/dev/null
ans=$(ask_task 10 "Create and identify a symlink" \
  "ln -s $WORK/hello.txt $WORK/link.txt && file $WORK/link.txt" \
  "ln -s creates a symbolic link. The 'file' command will say 'symbolic link' in its output. Answer: yes or no — does it say symbolic link?" \
  "yes")
if echo "$ans" | grep -qi "symbolic\|symlink\|yes"; then
  echo -e "  ${GREEN}✅ CORRECT! Well done!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  echo -e "  ${RED}❌ Not quite — 'file link.txt' should say 'symbolic link'${NC}"
fi
echo ""

day_results $score $total "day-02" "$LAB_DIR"
