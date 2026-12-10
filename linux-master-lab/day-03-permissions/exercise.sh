#!/bin/bash
# ============================================================
# DAY 03 — Permissions & Ownership
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
WORK="$LAB_DIR/day-03-permissions/workspace"
score=0; total=10

rm -rf "$WORK" && mkdir -p "$WORK"
echo "test content" > "$WORK/testfile.txt"
printf '#!/bin/bash\necho hello\n' > "$WORK/script.sh"

day_header "03" "Permissions & Ownership"
echo -e "  ${DIM}Quick reference:  rwx = 7 | rw- = 6 | r-x = 5 | r-- = 4 | --- = 0${NC}\n"

# ── TASK 1 ───────────────────────────────────────────────────
exp1=$(stat -c '%a' /etc/passwd)
ans=$(ask_task 1 "Read numeric permissions of /etc/passwd" \
  "stat -c '%a' /etc/passwd" \
  "stat -c '%a' prints NUMERIC permissions (like 644). %a = octal mode. Type the 3-digit number." \
  "$exp1")
check_answer "/etc/passwd permissions" "$exp1" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
exp2=$(stat -c '%U' /etc/shadow 2>/dev/null || echo "root")
ans=$(ask_task 2 "Who owns /etc/shadow?" \
  "stat -c '%U' /etc/shadow" \
  "stat -c '%U' prints the OWNER username. Shadow file stores password hashes — it should be owned by root." \
  "$exp2")
check_answer "/etc/shadow owner" "$exp2" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
chmod 755 "$WORK/script.sh"
ans=$(ask_task 3 "Apply chmod 755 and verify" \
  "chmod 755 $WORK/script.sh && stat -c '%a' $WORK/script.sh" \
  "chmod 755 = owner:rwx (7), group:r-x (5), others:r-x (5). Verify with stat -c '%a'. Answer: 755" \
  "755")
check_answer "chmod 755" "755" "$ans" score

# ── TASK 4 ───────────────────────────────────────────────────
chmod 600 "$WORK/testfile.txt"
ans=$(ask_task 4 "Apply chmod 600 and verify" \
  "chmod 600 $WORK/testfile.txt && stat -c '%a' $WORK/testfile.txt" \
  "chmod 600 = owner:rw- (6), group:--- (0), others:--- (0). Only the owner can read/write. Answer: 600" \
  "600")
check_answer "chmod 600" "600" "$ans" score

# ── TASK 5 ───────────────────────────────────────────────────
ans=$(ask_task 5 "What does 777 mean?" \
  "" \
  "7 in octal = 4+2+1 = read(4) + write(2) + execute(1). So 777 = everyone gets rwx." \
  "c")
echo -e "  Options: (a) read only  (b) read+write  (c) read+write+execute  (d) execute only"
# already printed by ask_task but re-check
check_answer "777 meaning" "c" "${ans,,}" score

# ── TASK 6 ───────────────────────────────────────────────────
exp6=$(find /usr/bin -perm -4000 -type f 2>/dev/null | wc -l)
ans=$(ask_task 6 "Find SUID files in /usr/bin" \
  "find /usr/bin -perm -4000 -type f 2>/dev/null | wc -l" \
  "SUID bit (4000) makes a file run as its OWNER, not the caller. find -perm -4000 finds them. Answer is a number." \
  "$exp6")
check_answer "SUID count" "$exp6" "$ans" score

# ── TASK 7 ───────────────────────────────────────────────────
ans=$(ask_task 7 "Test if file is executable" \
  "[ -x $WORK/script.sh ] && echo 'yes' || echo 'no'" \
  "[ -x file ] tests if the file has the execute bit set. After chmod 755, it should be executable → 'yes'" \
  "yes")
check_answer "-x test after chmod 755" "yes" "${ans,,}" score

# ── TASK 8 ───────────────────────────────────────────────────
exp8=$(ls -l "$WORK/script.sh" | awk '{print $1}')
ans=$(ask_task 8 "Read permission string with ls -l" \
  "ls -l $WORK/script.sh | awk '{print \$1}'" \
  "ls -l shows permissions like -rwxr-xr-x. awk prints only the first column. After chmod 755 it's -rwxr-xr-x" \
  "$exp8")
check_answer "ls -l permission string" "$exp8" "$ans" score

# ── TASK 9 ───────────────────────────────────────────────────
exp9=$(umask)
ans=$(ask_task 9 "Check default umask" \
  "umask" \
  "umask sets DEFAULT permissions for new files. Common value is 0022 (removes write for group/others)." \
  "$exp9")
check_answer "umask value" "$exp9" "$ans" score

# ── TASK 10 ──────────────────────────────────────────────────
ans=$(ask_task 10 "What does chmod 644 give the owner?" \
  "" \
  "644 = owner:rw- (6=4+2), group:r-- (4), others:r-- (4). Owner gets READ and WRITE but NOT execute." \
  "b")
echo -e "  Options: (a) read only  (b) read+write  (c) read+write+execute"
check_answer "chmod 644 owner perms" "b" "${ans,,}" score

day_results $score $total "day-03" "$LAB_DIR"
