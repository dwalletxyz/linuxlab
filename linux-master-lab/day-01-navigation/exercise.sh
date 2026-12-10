#!/bin/bash
# ============================================================
# DAY 01 — Navigation & File System
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
score=0; total=10

day_header "01" "Navigation & File System"

# ── TASK 1 ───────────────────────────────────────────────────
ans=$(ask_task 1 "Print your home directory" \
  "pwd" \
  "pwd = Print Working Directory. Run it from your home folder (~)" \
  "$HOME")
check_answer "pwd" "$HOME" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
exp2=$(ls -la /etc | wc -l)
ans=$(ask_task 2 "Count entries in /etc" \
  "ls -la /etc | wc -l" \
  "ls -la lists all files; wc -l counts lines. The result includes the header line." \
  "$exp2")
check_answer "ls /etc count" "$exp2" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
ans=$(ask_task 3 "Navigate then print path" \
  "cd /var/log && pwd" \
  "cd changes directory. pwd shows where you are after. Run both on one line." \
  "/var/log")
check_answer "cd /var/log && pwd" "/var/log" "$ans" score

# ── TASK 4 ───────────────────────────────────────────────────
exp4=$(file /bin/ls)
ans=$(ask_task 4 "Identify file type of /bin/ls" \
  "file /bin/ls" \
  "The 'file' command detects what kind of file it is. /bin/ls is a compiled binary." \
  "$exp4")
# flexible check — just look for ELF
if echo "$ans" | grep -qi "ELF"; then
  echo -e "  ${GREEN}✅ CORRECT! Well done!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  echo -e "  ${RED}❌ Not quite — expected output containing 'ELF'${NC}"
  echo -e "  ${DIM}   Full answer: $exp4${NC}"
fi
echo ""

# ── TASK 5 ───────────────────────────────────────────────────
exp5=$(stat -c '%n' /etc/hostname)
ans=$(ask_task 5 "Get filename from stat" \
  "stat /etc/hostname" \
  "Look at the first line of stat output — it shows 'File: /etc/hostname'. Just type: hostname" \
  "hostname")
check_answer "stat filename" "hostname" "$ans" score

# ── TASK 6 ───────────────────────────────────────────────────
exp6=$(basename /usr/bin/python3)
ans=$(ask_task 6 "Extract filename from path" \
  "basename /usr/bin/python3" \
  "basename strips the directory part. /usr/bin/python3 → just 'python3'" \
  "$exp6")
check_answer "basename result" "$exp6" "$ans" score

# ── TASK 7 ───────────────────────────────────────────────────
exp7=$(ls /etc | wc -l)
ans=$(ask_task 7 "Count entries in /etc (no hidden)" \
  "ls /etc | wc -l" \
  "Without -la, ls shows only visible entries. wc -l counts them." \
  "$exp7")
check_answer "ls /etc wc -l" "$exp7" "$ans" score

# ── TASK 8 ───────────────────────────────────────────────────
ans=$(ask_task 8 "Show your current shell" \
  "echo \$SHELL" \
  "\$SHELL is an environment variable storing your shell path. On Kali it's usually /usr/bin/zsh or /bin/bash" \
  "$SHELL")
check_answer "echo \$SHELL" "$SHELL" "$ans" score

# ── TASK 9 ───────────────────────────────────────────────────
exp9=$(ls -S /usr/bin | head -1)
ans=$(ask_task 9 "Find largest file in /usr/bin" \
  "ls -S /usr/bin | head -1" \
  "ls -S sorts by file SIZE (largest first). head -1 picks the top result." \
  "$exp9")
check_answer "largest /usr/bin file" "$exp9" "$ans" score

# ── TASK 10 ──────────────────────────────────────────────────
ans=$(ask_task 10 "Resolve full path of home (~)" \
  "realpath ~" \
  "realpath resolves symlinks and ~ (tilde) to the absolute path. Same as \$HOME." \
  "$HOME")
check_answer "realpath ~" "$HOME" "$ans" score

day_results $score $total "day-01" "$LAB_DIR"
