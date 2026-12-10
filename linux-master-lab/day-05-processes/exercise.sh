#!/bin/bash
# ============================================================
# DAY 05 — Process Management
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
score=0; total=10

day_header "05" "Process Management"

# ── TASK 1 ───────────────────────────────────────────────────
ans=$(ask_task 1 "Find your shell's PID" \
  "echo \$\$" \
  "\$\$ is a special variable that holds your current shell's Process ID (PID). It's a number like 1234." \
  "$$")
check_answer "current PID" "$$" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
exp2=$(ps aux | wc -l)
ans=$(ask_task 2 "Count all running processes" \
  "ps aux | wc -l" \
  "ps aux lists ALL processes. wc -l counts the lines (includes 1 header line). Answer is a number." \
  "$exp2")
check_answer "ps aux count" "$exp2" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
exp3=$(ps -p 1 -o comm= | tr -d ' ')
ans=$(ask_task 3 "What is PID 1?" \
  "ps -p 1 -o comm=" \
  "PID 1 is the first process started by the kernel. On modern Linux it's 'systemd'. -o comm= prints just the name." \
  "$exp3")
check_answer "PID 1 name" "$exp3" "$ans" score

# ── TASK 4 ───────────────────────────────────────────────────
sleep 60 &
SLEEP_PID=$!
exp4=$(jobs | wc -l)
ans=$(ask_task 4 "Start a background job" \
  "sleep 60 & && jobs | wc -l" \
  "The & sends a process to background. 'jobs' lists background jobs. Run sleep 60 & then immediately run jobs | wc -l." \
  "$exp4")
kill $SLEEP_PID 2>/dev/null
if [ "$ans" -ge 1 ] 2>/dev/null; then
  echo -e "  ${GREEN}✅ CORRECT! Well done!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  check_answer "background jobs" "$exp4" "$ans" score
fi
echo ""

# ── TASK 5 ───────────────────────────────────────────────────
exp5=$(lsof -p $$ 2>/dev/null | wc -l)
ans=$(ask_task 5 "Count open files for your shell" \
  "lsof -p \$\$ | wc -l" \
  "lsof = List Open Files. -p \$\$ targets YOUR shell process. Every process has stdin/stdout/stderr + more open." \
  "$exp5")
if [ "$ans" -gt 0 ] 2>/dev/null; then
  echo -e "  ${GREEN}✅ CORRECT! Well done!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  check_answer "lsof count" "$exp5" "$ans" score
fi
echo ""

# ── TASK 6 ───────────────────────────────────────────────────
sshd_running=$(pgrep sshd &>/dev/null && echo "yes" || echo "no")
ans=$(ask_task 6 "Check if SSH daemon is running" \
  "pgrep sshd && echo 'running' || echo 'not running'" \
  "pgrep searches for processes by name. If sshd is found it prints its PID (success). Answer: running or not running." \
  "$sshd_running")
if echo "${ans,,}" | grep -qE "running|yes|[0-9]+"; then
  echo -e "  ${GREEN}✅ CORRECT! Well done!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  check_answer "sshd running" "$sshd_running" "${ans,,}" score
fi
echo ""

# ── TASK 7 ───────────────────────────────────────────────────
exp7=$(ps aux --sort=-%mem | awk 'NR==2{print $11}' | xargs basename 2>/dev/null)
ans=$(ask_task 7 "Find top memory-consuming process" \
  "ps aux --sort=-%mem | awk 'NR==2{print \$11}' | xargs basename" \
  "--sort=-%mem sorts by memory descending. NR==2 skips the header. basename removes path. Answer is a process name." \
  "$exp7")
check_answer "top memory process" "$exp7" "$ans" score

# ── TASK 8 ───────────────────────────────────────────────────
exp8=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f1 | tr -d ' ')
ans=$(ask_task 8 "Get 1-minute load average" \
  "uptime | awk -F'load average:' '{print \$2}' | cut -d, -f1 | tr -d ' '" \
  "uptime shows load averages: 1min, 5min, 15min. We extract the first one. Answer looks like: 0.15 or 1.23" \
  "$exp8")
check_answer "1-min load average" "$exp8" "$ans" score

# ── TASK 9 ───────────────────────────────────────────────────
ans=$(ask_task 9 "What signal does 'kill' send by default?" \
  "" \
  "kill without -9 sends signal 15 = SIGTERM (polite shutdown request). kill -9 sends SIGKILL (force kill)." \
  "b")
echo -e "  Options: (a) SIGKILL (b) SIGTERM (c) SIGHUP (d) SIGSTOP"
check_answer "default kill signal" "b" "${ans,,}" score

# ── TASK 10 ──────────────────────────────────────────────────
ans=$(ask_task 10 "Trace system calls of ls" \
  "strace ls /tmp 2>&1 | tail -3" \
  "strace shows every system call a program makes. 2>&1 merges stderr (where strace writes) to stdout. Last line is usually +++ exited +++." \
  "yes")
if echo "$ans" | grep -qiE "exit|mmap|close|write|open|yes"; then
  echo -e "  ${GREEN}✅ CORRECT! You ran strace successfully!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  echo -e "  ${RED}❌ Not quite — run the strace command and check if it shows system calls${NC}"
fi
echo ""

day_results $score $total "day-05" "$LAB_DIR"
