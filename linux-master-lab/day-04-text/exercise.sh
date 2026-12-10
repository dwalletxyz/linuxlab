#!/bin/bash
# ============================================================
# DAY 04 — Text Processing
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
WORK="$LAB_DIR/day-04-text/workspace"
score=0; total=10

rm -rf "$WORK" && mkdir -p "$WORK"
cat > "$WORK/users.txt" << 'EOF'
alice:1001:admin
bob:1002:user
charlie:1003:user
diana:1004:admin
eve:1005:user
EOF

cat > "$WORK/access.log" << 'EOF'
192.168.1.10 GET /login 200
192.168.1.11 POST /login 401
192.168.1.10 GET /dashboard 200
192.168.1.12 GET /login 200
192.168.1.11 POST /login 401
192.168.1.11 POST /login 401
192.168.1.13 GET /admin 403
EOF

cat > "$WORK/numbers.txt" << 'EOF'
42
17
8
99
3
55
21
EOF

day_header "04" "Text Processing (grep/awk/sed/cut)"
echo -e "  ${DIM}Files ready: users.txt | access.log | numbers.txt${NC}"
echo -e "  ${DIM}Location: $WORK${NC}\n"

# ── TASK 1 ───────────────────────────────────────────────────
exp1=$(cut -d: -f1 "$WORK/users.txt" | wc -l)
ans=$(ask_task 1 "Extract usernames from users.txt" \
  "cut -d: -f1 $WORK/users.txt" \
  "cut splits lines by delimiter (-d:) and picks a field (-f1 = first field). How many usernames printed? Type the count." \
  "$exp1")
check_answer "cut usernames count" "$exp1" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
exp2=$(grep 'admin' "$WORK/users.txt" | wc -l)
ans=$(ask_task 2 "Count admin users with grep" \
  "grep 'admin' $WORK/users.txt | wc -l" \
  "grep finds lines matching a pattern. wc -l counts results. How many lines contain 'admin'?" \
  "$exp2")
check_answer "grep admin count" "$exp2" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
exp3=$(awk -F: '{print $2}' "$WORK/users.txt" | tail -1)
ans=$(ask_task 3 "Print UIDs with awk" \
  "awk -F: '{print \$2}' $WORK/users.txt | tail -1" \
  "awk -F: sets colon as separator. \$2 = second field (the UID). tail -1 gets the last one. Answer is a number." \
  "$exp3")
check_answer "last UID" "$exp3" "$ans" score

# ── TASK 4 ───────────────────────────────────────────────────
exp4=$(sed 's/user/regular/g' "$WORK/users.txt" | grep 'regular' | wc -l)
ans=$(ask_task 4 "Replace text with sed" \
  "sed 's/user/regular/g' $WORK/users.txt | grep 'regular' | wc -l" \
  "sed 's/old/new/g' replaces ALL occurrences. Then grep counts lines with 'regular'. Answer is a number." \
  "$exp4")
check_answer "sed replace count" "$exp4" "$ans" score

# ── TASK 5 ───────────────────────────────────────────────────
exp5=$(grep '401' "$WORK/access.log" | wc -l)
ans=$(ask_task 5 "Count 401 responses in log" \
  "grep '401' $WORK/access.log | wc -l" \
  "grep '401' finds failed requests. Count them with wc -l. 401 = Unauthorized (failed login)." \
  "$exp5")
check_answer "grep 401 count" "$exp5" "$ans" score

# ── TASK 6 ───────────────────────────────────────────────────
exp6=$(awk '{print $1}' "$WORK/access.log" | sort -u | wc -l)
ans=$(ask_task 6 "Count unique IPs in log" \
  "awk '{print \$1}' $WORK/access.log | sort -u | wc -l" \
  "awk prints the first column (IP). sort -u removes duplicates. wc -l counts unique IPs." \
  "$exp6")
check_answer "unique IPs" "$exp6" "$ans" score

# ── TASK 7 ───────────────────────────────────────────────────
exp7=$(sort -n "$WORK/numbers.txt" | head -1)
ans=$(ask_task 7 "Find smallest number" \
  "sort -n $WORK/numbers.txt | head -1" \
  "sort -n sorts NUMERICALLY (not alphabetically). head -1 gives the smallest. Answer is one number." \
  "$exp7")
check_answer "smallest number" "$exp7" "$ans" score

# ── TASK 8 ───────────────────────────────────────────────────
exp8=$(awk '{sum+=$1} END{print sum}' "$WORK/numbers.txt")
ans=$(ask_task 8 "Sum a column with awk" \
  "awk '{sum+=\$1} END{print sum}' $WORK/numbers.txt" \
  "awk adds each line to 'sum'. END{print sum} prints after processing all lines. Answer is the total." \
  "$exp8")
check_answer "awk sum" "$exp8" "$ans" score

# ── TASK 9 ───────────────────────────────────────────────────
ans=$(ask_task 9 "Convert to uppercase with tr" \
  "echo 'kali linux' | tr 'a-z' 'A-Z'" \
  "tr translates characters. 'a-z' → 'A-Z' converts all lowercase to uppercase. Type the result." \
  "KALI LINUX")
check_answer "tr uppercase" "KALI LINUX" "$ans" score

# ── TASK 10 ──────────────────────────────────────────────────
exp10=$(grep '401' "$WORK/access.log" | awk '{print $1}' | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')
ans=$(ask_task 10 "Find the IP with most failed logins" \
  "grep '401' $WORK/access.log | awk '{print \$1}' | sort | uniq -c | sort -rn | head -1 | awk '{print \$2}'" \
  "Chain: grep finds 401s → awk gets IPs → sort | uniq -c counts → sort -rn ranks highest first → head -1 picks top → awk gets IP." \
  "$exp10")
check_answer "most failed IP" "$exp10" "$ans" score

day_results $score $total "day-04" "$LAB_DIR"
