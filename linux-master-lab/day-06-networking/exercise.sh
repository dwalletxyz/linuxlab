#!/bin/bash
# ============================================================
# DAY 06 — Networking
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
score=0; total=10

day_header "06" "Networking"

# ── TASK 1 ───────────────────────────────────────────────────
exp1=$(hostname)
ans=$(ask_task 1 "Print your machine's hostname" \
  "hostname" \
  "hostname shows the name of your machine. On Kali the default is something like 'kali' or 'sims'." \
  "$exp1")
check_answer "hostname" "$exp1" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
ans=$(ask_task 2 "Find the loopback IP address" \
  "ip a show lo | grep 'inet ' | awk '{print \$2}' | cut -d/ -f1" \
  "The loopback interface is 'lo'. Its IP is ALWAYS 127.0.0.1 — it's how your machine talks to itself." \
  "127.0.0.1")
check_answer "loopback IP" "127.0.0.1" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
ans=$(ask_task 3 "DNS lookup for google.com" \
  "dig +short google.com | head -1" \
  "dig does DNS lookups. +short gives just the IP. head -1 picks the first result. Type the IP address returned." \
  "varies")
if echo "$ans" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$'; then
  echo -e "  ${GREEN}✅ CORRECT! DNS is working and google.com resolved to an IP!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  echo -e "  ${RED}❌ Not quite — the answer should be an IP address like 142.250.x.x${NC}"
fi
echo ""

# ── TASK 4 ───────────────────────────────────────────────────
exp4=$(ip r | grep default | awk '{print $3}' | head -1)
ans=$(ask_task 4 "Find your default gateway" \
  "ip r | grep default | awk '{print \$3}'" \
  "ip r shows the routing table. The 'default' route is your gateway (router). awk prints the 3rd column = gateway IP." \
  "$exp4")
check_answer "default gateway" "$exp4" "$ans" score

# ── TASK 5 ───────────────────────────────────────────────────
exp5=$(ss -tnl | grep -c LISTEN)
ans=$(ask_task 5 "Count listening TCP ports" \
  "ss -tnl | grep LISTEN | wc -l" \
  "ss = socket statistics. -t=TCP, -n=numeric, -l=listening. Count how many TCP ports are listening. Answer is a number." \
  "$exp5")
check_answer "listening TCP ports" "$exp5" "$ans" score

# ── TASK 6 ───────────────────────────────────────────────────
exp6=$(ping -c 1 127.0.0.1 | grep 'packets transmitted' | awk '{print $4}')
ans=$(ask_task 6 "Ping localhost and count received packets" \
  "ping -c 1 127.0.0.1" \
  "ping -c 1 sends ONE packet to 127.0.0.1 (localhost). Look at the summary line: '1 packets transmitted, X received'. Answer: 1" \
  "1")
check_answer "ping localhost received" "1" "$ans" score

# ── TASK 7 ───────────────────────────────────────────────────
ans=$(ask_task 7 "Reverse DNS lookup of 8.8.8.8" \
  "dig +short -x 8.8.8.8" \
  "dig -x does REVERSE lookup (IP → hostname). 8.8.8.8 is Google's DNS. It resolves to something with 'google' in the name." \
  "dns.google.")
result7=$(dig +short -x 8.8.8.8 2>/dev/null)
if echo "$ans" | grep -qi "google" || echo "$result7" | grep -qi "google"; then
  echo -e "  ${GREEN}✅ CORRECT! 8.8.8.8 belongs to Google!${NC}"; score=$((score+1))
elif [ "$ans" = "skip" ]; then
  echo -e "  ${YELLOW}⏭  Skipped${NC}"
else
  echo -e "  ${RED}❌ Not quite — 8.8.8.8 reverse resolves to dns.google. (contains 'google')${NC}"
fi
echo ""

# ── TASK 8 ───────────────────────────────────────────────────
exp8=$(arp -a 2>/dev/null | wc -l)
ans=$(ask_task 8 "Check ARP cache entries" \
  "arp -a | wc -l" \
  "ARP maps IP addresses to MAC addresses on your local network. arp -a shows the cache. Count the lines." \
  "$exp8")
check_answer "ARP cache entries" "$exp8" "$ans" score

# ── TASK 9 ───────────────────────────────────────────────────
ans=$(ask_task 9 "What is SSH's default port?" \
  "" \
  "SSH = Secure Shell. It listens on a well-known port. Hint: it's the same as the number of chromosomes in human cells." \
  "22")
check_answer "SSH default port" "22" "$ans" score

# ── TASK 10 ──────────────────────────────────────────────────
ans=$(ask_task 10 "What port does HTTPS use?" \
  "" \
  "HTTP uses port 80. HTTPS (HTTP Secure) uses port 80 + 363. Hint: it's a popular number in aviation (Boeing ___)" \
  "443")
check_answer "HTTPS default port" "443" "$ans" score

day_results $score $total "day-06" "$LAB_DIR"
