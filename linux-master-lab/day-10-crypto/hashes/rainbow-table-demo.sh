#!/bin/bash
# ============================================================
# Rainbow Table Demo — Why Password Salting Matters
# ============================================================
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║     RAINBOW TABLE / SALT DEMO        ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

PASSWORD="password"

echo -e "${BOLD}  Scenario: Two users both use '${PASSWORD}'${NC}"
echo ""

# Unsalted
UNSALTED=$(echo -n "$PASSWORD" | sha256sum | awk '{print $1}')
echo -e "  ${RED}WITHOUT SALT:${NC}"
echo -e "  User A hash: $UNSALTED"
echo -e "  User B hash: $UNSALTED"
echo -e "  ${RED}→ Identical hashes! One rainbow table lookup reveals both.${NC}"
echo ""

# Salted
SALT_A=$(openssl rand -hex 8)
SALT_B=$(openssl rand -hex 8)
SALTED_A=$(echo -n "${SALT_A}${PASSWORD}" | sha256sum | awk '{print $1}')
SALTED_B=$(echo -n "${SALT_B}${PASSWORD}" | sha256sum | awk '{print $1}')

echo -e "  ${GREEN}WITH SALT:${NC}"
echo -e "  User A salt: $SALT_A"
echo -e "  User A hash: $SALTED_A"
echo ""
echo -e "  User B salt: $SALT_B"
echo -e "  User B hash: $SALTED_B"
echo ""
echo -e "  ${GREEN}→ Different hashes even for the same password!${NC}"
echo -e "  ${GREEN}  Rainbow table attacks are defeated.${NC}"
echo ""

echo -e "${BOLD}  ── bcrypt / argon2 (modern approach) ──${NC}"
echo -e "  Modern password hashing uses intentionally SLOW algorithms:"
echo ""
echo -e "  ${CYAN}bcrypt${NC}   — built-in salt, configurable cost factor"
echo -e "  ${CYAN}argon2${NC}   — winner of Password Hashing Competition (PHC)"
echo -e "  ${CYAN}scrypt${NC}   — memory-hard, used by Litecoin mining"
echo -e "  ${CYAN}PBKDF2${NC}  — NIST standard, used in WPA2/WPA3"
echo ""

# Check if python bcrypt is available
if python3 -c "import bcrypt" 2>/dev/null; then
    echo -e "  ${GREEN}bcrypt demo:${NC}"
    python3 -c "
import bcrypt
password = b'password'
salt = bcrypt.gensalt(rounds=12)
hashed = bcrypt.hashpw(password, salt)
print(f'  Hash: {hashed.decode()}')
print(f'  Cost: 12 rounds (~250ms intentional delay)')
verified = bcrypt.checkpw(password, hashed)
print(f'  Verified: {verified}')
"
else
    echo -e "  ${YELLOW}  (Install python3-bcrypt to see bcrypt demo)${NC}"
    echo -e "  ${CYAN}  pip3 install bcrypt${NC}"
fi
echo ""

echo -e "${YELLOW}  Key Rule: Never store plaintext passwords.${NC}"
echo -e "${YELLOW}  Always use a slow, salted hashing algorithm.${NC}"
