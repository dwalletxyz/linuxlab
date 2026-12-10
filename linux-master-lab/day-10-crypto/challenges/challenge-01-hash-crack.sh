#!/bin/bash
# ============================================================
# Challenge 01 — Hash Crack
# Given a hash, find the original input from a wordlist
# ============================================================
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

score=0

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║   CHALLENGE 01 — HASH CRACK          ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

echo -e "  You are given several hashes. Find the plaintext."
echo -e "  All answers come from this wordlist:"
echo -e "  ${YELLOW}password, hello, kali, linux, admin, root, test, 12345, secret, dragon${NC}"
echo ""

check_hash() {
    local task="$1"
    local hash_type="$2"
    local target_hash="$3"
    local wordlist=("password" "hello" "kali" "linux" "admin" "root" "test" "12345" "secret" "dragon")

    echo -e "${BOLD}  $task${NC}"
    echo -e "  Hash ($hash_type): ${YELLOW}$target_hash${NC}"
    echo -ne "  Your answer: "
    read -r ans

    local correct=""
    for word in "${wordlist[@]}"; do
        case "$hash_type" in
            MD5)    h=$(echo -n "$word" | md5sum | awk '{print $1}') ;;
            SHA1)   h=$(echo -n "$word" | sha1sum | awk '{print $1}') ;;
            SHA256) h=$(echo -n "$word" | sha256sum | awk '{print $1}') ;;
        esac
        if [ "$h" = "$target_hash" ]; then
            correct="$word"
            break
        fi
    done

    if [ "$ans" = "$correct" ]; then
        echo -e "  ${GREEN}✅ CORRECT! The hash is '$correct'${NC}"
        score=$((score+1))
    else
        echo -e "  ${RED}❌ WRONG. The answer was: $correct${NC}"
    fi
    echo ""
}

# Generate hashes at runtime so they're correct for the system
H1=$(echo -n "kali" | md5sum | awk '{print $1}')
H2=$(echo -n "dragon" | sha1sum | awk '{print $1}')
H3=$(echo -n "secret" | sha256sum | awk '{print $1}')
H4=$(echo -n "admin" | md5sum | awk '{print $1}')
H5=$(echo -n "linux" | sha256sum | awk '{print $1}')

check_hash "Task 1: Crack the MD5 hash" "MD5" "$H1"
check_hash "Task 2: Crack the SHA-1 hash" "SHA1" "$H2"
check_hash "Task 3: Crack the SHA-256 hash" "SHA256" "$H3"
check_hash "Task 4: Crack the MD5 hash" "MD5" "$H4"
check_hash "Task 5: Crack the SHA-256 hash" "SHA256" "$H5"

echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo -e "${BOLD}  📊 CHALLENGE 01: $score/5${NC}"
[ "$score" -eq 5 ] && echo -e "  ${GREEN}🏆 Perfect score! You are a hash cracker.${NC}"
[ "$score" -ge 3 ] && [ "$score" -lt 5 ] && echo -e "  ${YELLOW}👍 Good! Try again for perfect.${NC}"
[ "$score" -lt 3 ] && echo -e "  ${RED}📖 Tip: Try computing the hashes yourself with md5sum/sha256sum.${NC}"
echo -e "${CYAN}${BOLD}  ═══════════════════════════════${NC}"
echo ""
echo -e "  ${YELLOW}Pro tip: Real attackers use rainbow tables and tools like hashcat.${NC}"
echo -e "  ${YELLOW}  hashcat -m 0 hash.txt wordlist.txt   (MD5 cracking)${NC}"
echo -e "  ${YELLOW}  hashcat -m 1400 hash.txt wordlist.txt (SHA256 cracking)${NC}"
