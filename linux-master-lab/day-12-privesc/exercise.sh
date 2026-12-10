#!/bin/bash
# ============================================================
# DAY 12 — Privilege Escalation Recon
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
score=0; total=10

day_header "12" "Privilege Escalation Recon (Kali)"
echo -e "  ${YELLOW}  ⚠️  Read-only recon commands only — no actual exploitation${NC}"
echo -e "  ${DIM}  These are the first commands you run after getting a shell on a target.${NC}\n"

# ── TASK 1 ───────────────────────────────────────────────────
exp1=$(whoami)
ans=$(ask_task 1 "Check who you are" \
  "id && whoami" \
  "id shows UID, GID and all groups. whoami shows just the username. Run both and type your USERNAME." \
  "$exp1")
check_answer "whoami output" "$exp1" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
exp2=$(sudo -l 2>/dev/null | grep -c 'NOPASSWD' || echo 0)
ans=$(ask_task 2 "List your sudo privileges" \
  "sudo -l 2>/dev/null | grep 'NOPASSWD' | wc -l" \
  "sudo -l lists what you can run as root. NOPASSWD means no password required — that's a priv esc path! Answer is a number." \
  "$exp2")
check_answer "NOPASSWD sudo count" "$exp2" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
exp3=$(uname -r)
ans=$(ask_task 3 "Get kernel version" \
  "uname -r" \
  "Kernel version is critical — older kernels have known exploits. The format is like: 6.1.0-kali9-amd64" \
  "$exp3")
check_answer "kernel version" "$exp3" "$ans" score

# ── TASK 4 ───────────────────────────────────────────────────
exp4=$(find / -perm -4000 -type f 2>/dev/null | wc -l)
ans=$(ask_task 4 "Count SUID binaries on the whole system" \
  "find / -perm -4000 -type f 2>/dev/null | wc -l" \
  "SUID files run as their OWNER (often root). Finding them is key for priv esc. 2>/dev/null hides permission errors." \
  "$exp4")
check_answer "total SUID count" "$exp4" "$ans" score

# ── TASK 5 ───────────────────────────────────────────────────
result5=$([ -w /etc/passwd ] && echo 'writable' || echo 'not writable')
ans=$(ask_task 5 "Check if /etc/passwd is writable" \
  "[ -w /etc/passwd ] && echo 'writable' || echo 'not writable'" \
  "If /etc/passwd is writable, you can add a root user! [ -w file ] tests write permission." \
  "$result5")
check_answer "/etc/passwd writable" "$result5" "${ans,,}" score

# ── TASK 6 ───────────────────────────────────────────────────
exp6=$(ls /etc/cron.d/ 2>/dev/null | wc -l)
ans=$(ask_task 6 "Count scheduled cron jobs" \
  "ls /etc/cron.d/ | wc -l" \
  "Cron jobs run commands on a schedule. If a cron job runs a script YOU can write to → priv esc!" \
  "$exp6")
check_answer "/etc/cron.d count" "$exp6" "$ans" score

# ── TASK 7 ───────────────────────────────────────────────────
exp7=$(getcap -r /usr/bin/ 2>/dev/null | wc -l)
ans=$(ask_task 7 "Check Linux capabilities" \
  "getcap -r /usr/bin/ 2>/dev/null | wc -l" \
  "Capabilities give specific root powers without full root. e.g. cap_net_raw lets ping work without root. Answer is a number." \
  "$exp7")
check_answer "capabilities count" "$exp7" "$ans" score

# ── TASK 8 ───────────────────────────────────────────────────
result8=$(groups | grep -c docker 2>/dev/null || echo 0)
ans=$(ask_task 8 "Check if you're in the docker group" \
  "groups" \
  "Being in the docker group = effectively root! 'groups' lists all your groups. Look for 'docker' in the output. yes or no?" \
  "$([ $result8 -gt 0 ] && echo 'yes' || echo 'no')")
if echo "${ans,,}" | grep -q "docker" || [ "${ans,,}" = "yes" -a $result8 -gt 0 ] || [ "${ans,,}" = "no" -a $result8 -eq 0 ]; then
  echo -e "  ${GREEN}✅ CORRECT!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  echo -e "  ${RED}❌ Not quite — run 'groups' and check if docker appears${NC}"
fi
echo ""

# ── TASK 9 ───────────────────────────────────────────────────
ans=$(ask_task 9 "Which SUID binary is best for priv esc?" \
  "find /usr/bin -perm -4000 -type f 2>/dev/null" \
  "Check https://gtfobins.github.io — it lists exploitable SUID binaries. 'find' with -exec can run commands as root." \
  "b")
echo -e "  ${CYAN}  (a) /usr/bin/ls  (b) /usr/bin/find  (c) /usr/bin/ping  (d) /usr/bin/cat${NC}"
check_answer "best SUID for priv esc" "b" "${ans,,}" score

# ── TASK 10 ──────────────────────────────────────────────────
exp10=$(find /tmp /var/tmp -writable -type d 2>/dev/null | wc -l)
ans=$(ask_task 10 "Find world-writable directories" \
  "find /tmp /var/tmp -writable -type d 2>/dev/null | wc -l" \
  "World-writable dirs are great places to drop files during an attack or upload tools. /tmp is always writable." \
  "$exp10")
check_answer "world-writable dirs" "$exp10" "$ans" score

day_results $score $total "day-12" "$LAB_DIR"
