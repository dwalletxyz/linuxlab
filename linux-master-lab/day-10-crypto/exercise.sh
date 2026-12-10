#!/bin/bash
# ============================================================
# DAY 10 — Cryptography & Hashing
# ============================================================
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LAB_DIR/tools/lib.sh"
WORK="$LAB_DIR/day-10-crypto/workspace"
score=0; total=10

rm -rf "$WORK" && mkdir -p "$WORK"
echo "Kali Linux Master" > "$WORK/plaintext.txt"

day_header "10" "Cryptography & Hashing"
echo -e "  ${DIM}Quick reference:${NC}"
echo -e "  ${DIM}  MD5 = 32 hex chars | SHA1 = 40 | SHA256 = 64 | SHA512 = 128${NC}"
echo -e "  ${DIM}  Base64 encodes binary as printable text (ends with = padding)${NC}\n"

# ── TASK 1 ───────────────────────────────────────────────────
exp1=$(echo -n 'password' | md5sum | awk '{print $1}')
ans=$(ask_task 1 "MD5 hash of the word 'password'" \
  "echo -n 'password' | md5sum | awk '{print \$1}'" \
  "echo -n prints WITHOUT a newline (important!). md5sum hashes it. awk '{print \$1}' removes the trailing dash. Copy-paste the hash." \
  "$exp1")
check_answer "md5 of 'password'" "$exp1" "$ans" score

# ── TASK 2 ───────────────────────────────────────────────────
exp2=$(echo -n 'kali' | sha256sum | awk '{print $1}')
ans=$(ask_task 2 "SHA256 hash of the word 'kali'" \
  "echo -n 'kali' | sha256sum | awk '{print \$1}'" \
  "Same pattern as MD5 but using sha256sum. The result will be a 64-character hex string. Copy the full hash." \
  "$exp2")
check_answer "sha256 of 'kali'" "$exp2" "$ans" score

# ── TASK 3 ───────────────────────────────────────────────────
exp3=$(echo -n 'Hello' | base64)
ans=$(ask_task 3 "Base64 encode the word 'Hello'" \
  "echo -n 'Hello' | base64" \
  "base64 converts text to a safe printable format. 'Hello' becomes 'SGVsbG8='. The = at the end is padding." \
  "$exp3")
check_answer "base64 of 'Hello'" "$exp3" "$ans" score

# ── TASK 4 ───────────────────────────────────────────────────
exp4=$(echo 'S2FsaQ==' | base64 -d)
ans=$(ask_task 4 "Decode a base64 string" \
  "echo 'S2FsaQ==' | base64 -d" \
  "base64 -d DECODES. 'S2FsaQ==' decodes to a word you know well. Type what it prints." \
  "$exp4")
check_answer "base64 decode S2FsaQ==" "$exp4" "$ans" score

# ── TASK 5 ───────────────────────────────────────────────────
exp5=$(sha256sum "$WORK/plaintext.txt" | awk '{print $1}')
ans=$(ask_task 5 "Hash a file with SHA256" \
  "sha256sum $WORK/plaintext.txt | awk '{print \$1}'" \
  "sha256sum works on files too! awk removes the filename. The hash changes if the file changes even by 1 byte." \
  "$exp5")
check_answer "sha256sum of plaintext.txt" "$exp5" "$ans" score

# ── TASK 6 ───────────────────────────────────────────────────
exp6=$(echo -n 'AB' | xxd -p)
ans=$(ask_task 6 "Hex encode the string 'AB'" \
  "echo -n 'AB' | xxd -p" \
  "xxd -p outputs pure hex (no formatting). A=0x41, B=0x42. So 'AB' → 4142. Type the hex output." \
  "$exp6")
check_answer "hex of 'AB'" "$exp6" "$ans" score

# ── TASK 7 ───────────────────────────────────────────────────
ans=$(ask_task 7 "How long is a hex-encoded 8-byte value?" \
  "openssl rand -hex 8" \
  "Run the command and COUNT the characters. 1 byte = 2 hex digits. So 8 bytes = ? characters. Type the number." \
  "16")
check_answer "8 bytes hex length" "16" "$ans" score

# ── TASK 8 ───────────────────────────────────────────────────
exp8=$(echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m')
ans=$(ask_task 8 "ROT13 cipher" \
  "echo 'Hello' | tr 'A-Za-z' 'N-ZA-Mn-za-m'" \
  "ROT13 rotates each letter by 13 positions. H→U, e→r, l→y, l→y, o→b. Run it and type the result." \
  "$exp8")
check_answer "ROT13 of Hello" "$exp8" "$ans" score

# ── TASK 9 ───────────────────────────────────────────────────
ans=$(ask_task 9 "How many hex characters in a SHA256 hash?" \
  "echo -n 'test' | sha256sum | awk '{print \$1}' | wc -c" \
  "Run the command and subtract 1 for the newline. Or just count: SHA256 = 256 bits = 32 bytes = 64 hex chars." \
  "64")
check_answer "SHA256 hex length" "64" "$ans" score

# ── TASK 10 ──────────────────────────────────────────────────
ans=$(ask_task 10 "Identify this hash type: 5f4dcc3b5aa765d61d8327deb882cf99" \
  "echo -n '5f4dcc3b5aa765d61d8327deb882cf99' | wc -c" \
  "Count the characters: 32 chars = MD5, 40 = SHA1, 64 = SHA256, 128 = SHA512. This hash is 32 chars long." \
  "b")
echo -e "  Options: (a) SHA1  (b) MD5  (c) SHA256  (d) SHA512"
check_answer "identify MD5 hash" "b" "${ans,,}" score

day_results $score $total "day-10" "$LAB_DIR"
