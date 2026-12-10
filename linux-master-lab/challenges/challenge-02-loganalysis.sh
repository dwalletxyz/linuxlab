#!/bin/bash
# ============================================================
# 🏆 CHALLENGE 02 — Log Analysis (CTF Style)
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOGFILE="$LAB_DIR/logs/challenge.log"
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'
score=0; total=6

check() {
  local task="$1"; local expected="$2"; local actual="$3"
  if [ "$actual" = "$expected" ]; then
    echo -e "  ${GREEN}✅ +1 — $task${NC}"; score=$((score+1))
  else
    echo -e "  ${RED}✗  — $task${NC} (expected: ${GREEN}$expected${NC})"
  fi
}

# Generate challenge log
mkdir -p "$LAB_DIR/logs"
cat > "$LOGFILE" << 'EOF'
2024-01-15 08:01:22 192.168.1.100 GET /index.html 200
2024-01-15 08:02:11 192.168.1.101 POST /login 401
2024-01-15 08:02:15 192.168.1.101 POST /login 401
2024-01-15 08:02:19 192.168.1.101 POST /login 401
2024-01-15 08:03:00 192.168.1.102 GET /admin 403
2024-01-15 08:04:30 192.168.1.100 GET /dashboard 200
2024-01-15 08:05:11 10.0.0.5 GET /secret.txt 200
2024-01-15 08:06:00 192.168.1.101 POST /login 401
2024-01-15 08:07:22 192.168.1.103 GET /index.html 200
2024-01-15 08:08:00 10.0.0.5 GET /flag.txt 200
2024-01-15 08:09:11 192.168.1.104 GET /admin 403
2024-01-15 08:10:00 192.168.1.101 POST /login 200
2024-01-15 08:11:00 192.168.1.100 GET /logout 200
2024-01-15 08:12:33 10.0.0.5 POST /upload 200
2024-01-15 08:13:00 192.168.1.102 GET /robots.txt 200
EOF

clear
echo -e "${YELLOW}${BOLD}"
echo "  ┌─────────────────────────────────────────┐"
echo "  │  🏆 CHALLENGE 02 — Log Analysis          │"
echo "  │  Difficulty: ⭐⭐⭐☆☆  (Intermediate)     │"
echo "  └─────────────────────────────────────────┘"
echo -e "${NC}"
echo -e "  ${CYAN}Log file: $LOGFILE${NC}"
echo -e "  ${CYAN}Analyze the log and answer each question.${NC}"
echo ""

echo -e "${BOLD}  Q1: How many total requests in the log?${NC}"
echo -ne "  > "
read -r a1
expected1=$(wc -l < "$LOGFILE")
check "total requests" "$expected1" "$a1"
echo ""

echo -e "${BOLD}  Q2: Which IP made the most failed login attempts (401)?${NC}"
echo -ne "  > "
read -r a2
expected2=$(grep '401' "$LOGFILE" | awk '{print $3}' | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')
check "most failed logins IP" "$expected2" "$a2"
echo ""

echo -e "${BOLD}  Q3: How many 403 Forbidden responses?${NC}"
echo -ne "  > "
read -r a3
expected3=$(grep -c ' 403' "$LOGFILE")
check "403 count" "$expected3" "$a3"
echo ""

echo -e "${BOLD}  Q4: Which IP accessed secret.txt and flag.txt?${NC}"
echo -ne "  > "
read -r a4
expected4=$(grep -E 'secret\.txt|flag\.txt' "$LOGFILE" | awk '{print $3}' | sort -u | head -1)
check "suspicious IP" "$expected4" "$a4"
echo ""

echo -e "${BOLD}  Q5: At what time did the successful login occur? (HH:MM:SS)${NC}"
echo -ne "  > "
read -r a5
expected5=$(grep 'POST /login 200' "$LOGFILE" | awk '{print $2}')
check "successful login time" "$expected5" "$a5"
echo ""

echo -e "${BOLD}  Q6: How many unique IPs are in the log?${NC}"
echo -ne "  > "
read -r a6
expected6=$(awk '{print $3}' "$LOGFILE" | sort -u | wc -l)
check "unique IPs" "$expected6" "$a6"
echo ""

echo ""
echo -e "${CYAN}${BOLD}  ════════════════════════════════════${NC}"
echo -e "${BOLD}  🏆 CHALLENGE 02 SCORE: $score/$total${NC}"
[ "$score" -eq "$total" ] && echo -e "  ${GREEN}🌟 PERFECT! You're a log analysis pro!${NC}"
[ "$score" -ge 4 ] && [ "$score" -lt "$total" ] && echo -e "  ${GREEN}🎯 Great job!${NC}"
[ "$score" -lt 4 ] && echo -e "  ${YELLOW}💪 Review text processing — Day 04.${NC}"
echo -e "${CYAN}${BOLD}  ════════════════════════════════════${NC}"
