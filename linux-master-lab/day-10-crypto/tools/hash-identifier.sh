#!/bin/bash
# ============================================================
# Hash Identifier — Guess the hash type by length and format
# ============================================================
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

identify() {
  local h="$1"
  local len="${#h}"
  local hex_only=true

  # Check if purely hex
  if ! [[ "$h" =~ ^[0-9a-fA-F]+$ ]]; then
    hex_only=false
  fi

  echo -e "${BOLD}  Input:${NC}  ${YELLOW}${h}${NC}"
  echo -e "${BOLD}  Length:${NC} ${len} characters"
  echo ""

  if $hex_only; then
    case "$len" in
      32) echo -e "  ${GREEN}→ Likely MD5${NC}      (128-bit / 32 hex chars)"
          echo -e "     Used by: legacy file checksums, old password storage (broken!)" ;;
      40) echo -e "  ${GREEN}→ Likely SHA-1 or RIPEMD-160${NC}  (160-bit / 40 hex chars)"
          echo -e "     SHA-1:      general hashing, old TLS certs (deprecated)"
          echo -e "     RIPEMD-160: Bitcoin address derivation (Hash160 step)" ;;
      48) echo -e "  ${GREEN}→ Likely Tiger-192 or similar${NC}  (192-bit / 48 hex chars)" ;;
      56) echo -e "  ${GREEN}→ Likely SHA-224${NC}  (224-bit / 56 hex chars)" ;;
      64) echo -e "  ${GREEN}→ Likely SHA-256 or keccak-256${NC}  (256-bit / 64 hex chars)"
          echo -e "     SHA-256:    Bitcoin double-hash, file integrity, TLS"
          echo -e "     keccak-256: Ethereum address derivation, tx/block hashes" ;;
      96) echo -e "  ${GREEN}→ Likely SHA-384${NC}  (384-bit / 96 hex chars)" ;;
      128) echo -e "  ${GREEN}→ Likely SHA-512${NC}  (512-bit / 128 hex chars)"
           echo -e "     Used by: BIP32 HD wallet derivation (HMAC-SHA512), Ed25519 internally" ;;
      *)  echo -e "  ${YELLOW}→ Unusual length. Could be truncated or non-standard.${NC}" ;;
    esac
  else
    # Non-hex — check for other encodings
    if [[ "$h" =~ ^[A-Za-z0-9+/]+=*$ ]]; then
      echo -e "  ${GREEN}→ Looks like Base64${NC} (not a raw hash — it may encode a hash)"
      echo -e "     Decode with: echo '${h}' | base64 -d | xxd"
    elif [[ "$h" =~ ^\$2[aby]\$ ]]; then
      echo -e "  ${GREEN}→ Looks like bcrypt${NC} (60 chars, starts with \$2b\$)"
      echo -e "     Cost factor: $(echo "$h" | cut -d'$' -f3)"
    elif [[ "$h" =~ ^\$argon2 ]]; then
      echo -e "  ${GREEN}→ Looks like Argon2${NC} (modern memory-hard password hash)"
    elif [[ "$h" =~ ^\$6\$ ]]; then
      echo -e "  ${GREEN}→ Looks like SHA-512 crypt${NC} (Linux /etc/shadow format)"
    elif [[ "$h" =~ ^\$5\$ ]]; then
      echo -e "  ${GREEN}→ Looks like SHA-256 crypt${NC} (Linux /etc/shadow format)"
    elif [[ "$h" =~ ^\$1\$ ]]; then
      echo -e "  ${GREEN}→ Looks like MD5 crypt${NC} (old Linux /etc/shadow — insecure)"
    elif [[ "$h" =~ ^[123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz]{25,44}$ ]]; then
      echo -e "  ${GREEN}→ Looks like Base58${NC}"
      if [ "$len" -ge 25 ] && [ "$len" -le 34 ]; then
        echo -e "     Possibly a Bitcoin P2PKH address (25–34 chars)"
      elif [ "$len" -ge 43 ] && [ "$len" -le 44 ]; then
        echo -e "     Possibly a Solana address (43–44 chars = 32-byte pubkey)"
      fi
    elif [[ "$h" =~ ^bc1 ]]; then
      if [[ "$h" =~ ^bc1q ]]; then
        echo -e "  ${GREEN}→ Bitcoin Bech32 / SegWit address (P2WPKH or P2WSH)${NC}"
      elif [[ "$h" =~ ^bc1p ]]; then
        echo -e "  ${GREEN}→ Bitcoin Bech32m / Taproot address (P2TR)${NC}"
      fi
    elif [[ "$h" =~ ^0x[0-9a-fA-F]{40}$ ]]; then
      echo -e "  ${GREEN}→ Looks like an Ethereum address${NC} (0x + 40 hex chars = 20 bytes)"
      echo -e "     Derived by: keccak-256(pubkey) → take last 20 bytes"
    else
      echo -e "  ${YELLOW}→ Unknown format. Length: $len${NC}"
    fi
  fi
  echo ""
}

# ── Interactive or argument mode ────────────────────────────────
clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║         HASH IDENTIFIER              ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

if [ $# -gt 0 ]; then
  for arg in "$@"; do
    identify "$arg"
    echo -e "  ─────────────────────────────────────"
  done
else
  echo -e "  Enter a hash/address to identify (or 'q' to quit):"
  echo -e "  ${YELLOW}  Usage: bash hash-identifier.sh <hash>${NC}"
  echo -e "  ${YELLOW}  Or run interactively:${NC}"
  echo ""
  while true; do
    echo -ne "  > "
    read -r input
    [ "$input" = "q" ] || [ -z "$input" ] && break
    echo ""
    identify "$input"
    echo -e "  ─────────────────────────────────────"
  done
fi

echo -e "${BOLD}  Quick Reference — Hash Lengths:${NC}"
echo -e "  32 chars = MD5"
echo -e "  40 chars = SHA-1 / RIPEMD-160"
echo -e "  64 chars = SHA-256 / keccak-256"
echo -e "  128 chars = SHA-512"
echo -e "  42 chars (0x...) = Ethereum address"
echo -e "  26-34 chars (Base58) = Bitcoin P2PKH"
echo -e "  43-44 chars (Base58) = Solana address"
