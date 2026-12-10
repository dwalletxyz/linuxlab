#!/bin/bash
# ============================================================
# Hash Demo — MD5, SHA1, SHA256, SHA512, RIPEMD160
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

INPUT="KaliLinux2024"

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║         HASH ALGORITHM DEMO          ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  Input string: ${YELLOW}${INPUT}${NC}"
echo ""

echo -e "${BOLD}  ── Cryptographic Hashes ──────────────${NC}"

MD5=$(echo -n "$INPUT" | md5sum | awk '{print $1}')
echo -e "  ${GREEN}MD5      (128-bit / 32 chars):${NC}"
echo -e "  $MD5"
echo ""

SHA1=$(echo -n "$INPUT" | sha1sum | awk '{print $1}')
echo -e "  ${GREEN}SHA-1    (160-bit / 40 chars):${NC}"
echo -e "  $SHA1"
echo ""

SHA256=$(echo -n "$INPUT" | sha256sum | awk '{print $1}')
echo -e "  ${GREEN}SHA-256  (256-bit / 64 chars):${NC}"
echo -e "  $SHA256"
echo ""

SHA512=$(echo -n "$INPUT" | sha512sum | awk '{print $1}')
echo -e "  ${GREEN}SHA-512  (512-bit / 128 chars):${NC}"
echo -e "  $SHA512"
echo ""

RMD160=$(echo -n "$INPUT" | openssl dgst -ripemd160 2>/dev/null | awk '{print $2}')
echo -e "  ${GREEN}RIPEMD-160 (160-bit / 40 chars):${NC}"
echo -e "  ${RMD160:-[openssl ripemd160 not available]}"
echo ""

echo -e "${BOLD}  ── Avalanche Effect Demo ──────────────${NC}"
echo -e "  Changing just ONE character:"
echo ""
INPUT2="KaliLinux2025"
SHA256B=$(echo -n "$INPUT2" | sha256sum | awk '{print $1}')
echo -e "  Input A: ${YELLOW}${INPUT}${NC}  → ${SHA256}"
echo -e "  Input B: ${YELLOW}${INPUT2}${NC}  → ${SHA256B}"
echo ""
echo -e "  ${GREEN}Notice how completely different the hashes are!${NC}"
echo ""

echo -e "${BOLD}  ── Encoding (not hashing) ─────────────${NC}"
B64=$(echo -n "$INPUT" | base64)
HEX=$(echo -n "$INPUT" | xxd -p | tr -d '\n')
echo -e "  ${GREEN}Base64:${NC} $B64"
echo -e "  ${GREEN}Hex:   ${NC} $HEX"
echo ""
echo -e "  ${YELLOW}Note: Encoding is reversible. Hashing is not.${NC}"
