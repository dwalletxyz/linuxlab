#!/bin/bash
# ============================================================
# DAY 07 — Shell Scripting
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
WORK="$LAB_DIR/day-07-scripting/workspace"
score=0; total=10

rm -rf "$WORK" && mkdir -p "$WORK"

day_header "07" "Shell Scripting"
echo -e "  ${DIM}For script tasks: write the script, run it in terminal, type the output here.${NC}\n"

# ── TASK 1 ───────────────────────────────────────────────────
ans=$(ask_task 1 "Variable output" \
  "name='Kali'; echo \"Hello \$name\"" \
  "Variables in bash use \$name to read. Set with name='value', read with \$name. Run the command and type the output." \
  "Hello Kali")
check_answer "variable echo" "Hello Kali" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
ans=$(ask_task 2 "Arithmetic expansion" \
  "echo \$((10 + 5 * 2))" \
  "\$((...)) does math in bash. Remember: * before +. So 5*2=10, then 10+10=20." \
  "20")
check_answer "arithmetic 10+5*2" "20" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
ans=$(ask_task 3 "For loop — count output lines" \
  "for i in 1 2 3 4 5; do echo \$i; done | wc -l" \
  "The loop runs once per item (1 2 3 4 5 = 5 items). Each iteration prints a line. wc -l counts them." \
  "5")
check_answer "for loop 5 iterations" "5" "$ans" score

# ── TASK 4 ───────────────────────────────────────────────────
cat > "$WORK/hello.sh" << 'SCRIPT'
#!/bin/bash
echo "Hello Kali"
SCRIPT
chmod +x "$WORK/hello.sh"
ans=$(ask_task 4 "Write and run a script" \
  "bash $WORK/hello.sh" \
  "A template script was created for you at $WORK/hello.sh. Just run it! It prints: Hello Kali" \
  "Hello Kali")
check_answer "hello.sh output" "Hello Kali" "$ans" score

# ── TASK 5 ───────────────────────────────────────────────────
result5=$([ "$USER" = 'root' ] && echo 'admin' || echo 'user')
ans=$(ask_task 5 "Conditional — check if root" \
  "[ \"\$USER\" = 'root' ] && echo 'admin' || echo 'user'" \
  "[ ... ] is a test. && runs if true, || runs if false. If you're NOT root, it prints 'user'." \
  "$result5")
check_answer "user condition" "$result5" "${ans,,}" score

# ── TASK 6 ───────────────────────────────────────────────────
ans=$(ask_task 6 "Correct way to read a file line by line" \
  "" \
  "Common mistake: 'for line in file' splits on spaces too. The correct way uses 'while read' with IFS= to preserve spaces." \
  "b")
echo -e "  ${CYAN}  Options:${NC}"
echo -e "  ${CYAN}  (a) for line in file.txt; do ...${NC}"
echo -e "  ${CYAN}  (b) while IFS= read -r line; do ... done < file.txt${NC}"
echo -e "  ${CYAN}  (c) read file.txt${NC}"
check_answer "correct file reading" "b" "${ans,,}" score

# ── TASK 7 ───────────────────────────────────────────────────
ans=$(ask_task 7 "Call a function with an argument" \
  "greet() { echo \"Hi \$1\"; }; greet World" \
  "Define function with name() { ... }. \$1 is the first argument passed. greet World → \$1='World' → 'Hi World'" \
  "Hi World")
check_answer "function with arg" "Hi World" "$ans" score

# ── TASK 8 ───────────────────────────────────────────────────
ans=$(ask_task 8 "Check exit code of a failed command" \
  "ls /nonexistent 2>/dev/null; echo \$?" \
  "\$? holds the exit code of the LAST command. 0 = success. Non-zero = failure. ls on a missing path fails with code 2." \
  "2")
check_answer "failed command exit code" "2" "$ans" score

# ── TASK 9 ───────────────────────────────────────────────────
ans=$(ask_task 9 "Count words with pipe" \
  "echo 'hello world' | wc -w" \
  "wc -w counts WORDS (separated by spaces). 'hello world' has 2 words." \
  "2")
check_answer "wc -w of 2 words" "2" "$ans" score

# ── TASK 10 ──────────────────────────────────────────────────
ans=$(ask_task 10 "Best way to ping sweep 192.168.1.1–5" \
  "" \
  "Option b uses seq to generate numbers, -c 1 pings once, &>/dev/null silences output, && checks success." \
  "b")
echo -e "  ${CYAN}  (a) for ip in {1..5}; do ping 192.168.1.\$ip; done${NC}"
echo -e "  ${CYAN}  (b) for ip in \$(seq 1 5); do ping -c 1 192.168.1.\$ip &>/dev/null && echo \"\$ip up\"; done${NC}"
echo -e "  ${CYAN}  (c) ping 192.168.1.0/24${NC}"
check_answer "correct ping sweep" "b" "${ans,,}" score

day_results $score $total "day-07" "$LAB_DIR"
