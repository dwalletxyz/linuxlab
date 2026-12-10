#!/bin/bash
# ============================================================
# Encode / Decode Toolkit — Base64, Hex, URL, ROT13, Binary
# ============================================================
GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
BOLD='\033[1m'; NC='\033[0m'

show_menu() {
  clear
  echo -e "${CYAN}${BOLD}"
  echo "  ╔══════════════════════════════════════╗"
  echo "  ║      ENCODE / DECODE TOOLKIT         ║"
  echo "  ╚══════════════════════════════════════╝"
  echo -e "${NC}"
  echo -e "  Choose an operation:"
  echo ""
  echo -e "  ${BOLD}Encoding${NC}"
  echo -e "   1) Base64 encode"
  echo -e "   2) Base64 decode"
  echo -e "   3) Hex encode"
  echo -e "   4) Hex decode"
  echo -e "   5) URL encode"
  echo -e "   6) URL decode"
  echo -e "   7) ROT13"
  echo -e "   8) Binary (ASCII → bits)"
  echo ""
  echo -e "  ${BOLD}Hashing${NC}"
  echo -e "   9) Hash a string (all algorithms)"
  echo -e "  10) Hash a file"
  echo ""
  echo -e "  ${BOLD}Crypto${NC}"
  echo -e "  11) AES-256-CBC encrypt string"
  echo -e "  12) AES-256-CBC decrypt string"
  echo -e "  13) Generate random key (hex)"
  echo ""
  echo -e "   q) Quit"
  echo ""
  echo -ne "  Choice: "
}

get_input() {
  echo -ne "  Input: "
  read -r VALUE
}

while true; do
  show_menu
  read -r choice
  echo ""

  case "$choice" in
    1)
      get_input
      RESULT=$(echo -n "$VALUE" | base64)
      echo -e "  ${GREEN}Base64:${NC} $RESULT"
      ;;

    2)
      get_input
      RESULT=$(echo "$VALUE" | base64 -d 2>/dev/null)
      if [ $? -eq 0 ]; then
        echo -e "  ${GREEN}Decoded:${NC} $RESULT"
      else
        echo -e "  ${RED}Error: not valid Base64${NC}"
      fi
      ;;

    3)
      get_input
      RESULT=$(echo -n "$VALUE" | xxd -p | tr -d '\n')
      echo -e "  ${GREEN}Hex:${NC} $RESULT"
      ;;

    4)
      get_input
      RESULT=$(echo -n "$VALUE" | xxd -r -p 2>/dev/null)
      if [ $? -eq 0 ]; then
        echo -e "  ${GREEN}Decoded:${NC} $RESULT"
      else
        echo -e "  ${RED}Error: not valid hex${NC}"
      fi
      ;;

    5)
      get_input
      RESULT=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.stdin.read().rstrip()))" <<< "$VALUE")
      echo -e "  ${GREEN}URL encoded:${NC} $RESULT"
      ;;

    6)
      get_input
      RESULT=$(python3 -c "import urllib.parse,sys; print(urllib.parse.unquote(sys.stdin.read().rstrip()))" <<< "$VALUE")
      echo -e "  ${GREEN}URL decoded:${NC} $RESULT"
      ;;

    7)
      get_input
      RESULT=$(echo -n "$VALUE" | tr 'A-Za-z' 'N-ZA-Mn-za-m')
      echo -e "  ${GREEN}ROT13:${NC} $RESULT"
      echo -e "  ${YELLOW}  (ROT13 is its own inverse — apply again to decode)${NC}"
      ;;

    8)
      get_input
      RESULT=$(echo -n "$VALUE" | xxd -b | awk '{for(i=2;i<=NF-6;i++) printf $i " "; print ""}' | tr -d '\n')
      echo -e "  ${GREEN}Binary bits:${NC}"
      echo -e "  $RESULT"
      ;;

    9)
      get_input
      echo -e "  ${BOLD}Hashes of:${NC} '${YELLOW}${VALUE}${NC}'"
      echo -e "  MD5     : $(echo -n "$VALUE" | md5sum | awk '{print $1}')"
      echo -e "  SHA-1   : $(echo -n "$VALUE" | sha1sum | awk '{print $1}')"
      echo -e "  SHA-256 : $(echo -n "$VALUE" | sha256sum | awk '{print $1}')"
      echo -e "  SHA-512 : $(echo -n "$VALUE" | sha512sum | awk '{print $1}')"
      RMD=$(echo -n "$VALUE" | openssl dgst -ripemd160 2>/dev/null | awk '{print $2}')
      [ -n "$RMD" ] && echo -e "  RMD-160 : $RMD"
      ;;

    10)
      echo -ne "  File path: "
      read -r FPATH
      if [ -f "$FPATH" ]; then
        echo -e "  ${BOLD}Hashes of:${NC} ${YELLOW}${FPATH}${NC}"
        echo -e "  MD5     : $(md5sum "$FPATH" | awk '{print $1}')"
        echo -e "  SHA-1   : $(sha1sum "$FPATH" | awk '{print $1}')"
        echo -e "  SHA-256 : $(sha256sum "$FPATH" | awk '{print $1}')"
        echo -e "  SHA-512 : $(sha512sum "$FPATH" | awk '{print $1}')"
      else
        echo -e "  ${RED}File not found: $FPATH${NC}"
      fi
      ;;

    11)
      get_input
      echo -ne "  Password: "
      read -r PASS
      RESULT=$(echo -n "$VALUE" | openssl enc -aes-256-cbc -pbkdf2 -pass "pass:$PASS" 2>/dev/null | base64)
      echo -e "  ${GREEN}Encrypted (base64):${NC}"
      echo -e "  $RESULT"
      ;;

    12)
      get_input
      echo -ne "  Password: "
      read -r PASS
      RESULT=$(echo "$VALUE" | base64 -d | openssl enc -d -aes-256-cbc -pbkdf2 -pass "pass:$PASS" 2>/dev/null)
      if [ $? -eq 0 ]; then
        echo -e "  ${GREEN}Decrypted:${NC} $RESULT"
      else
        echo -e "  ${RED}Decryption failed — wrong password or corrupted data.${NC}"
      fi
      ;;

    13)
      echo -ne "  Key length in bytes (e.g. 32 for 256-bit): "
      read -r KLEN
      KLEN=${KLEN:-32}
      KEY=$(openssl rand -hex "$KLEN")
      echo -e "  ${GREEN}Random key (${KLEN} bytes / $((KLEN*8)) bits):${NC}"
      echo -e "  ${YELLOW}${KEY}${NC}"
      ;;

    q|Q)
      echo -e "  Goodbye!"
      break
      ;;

    *)
      echo -e "  ${RED}Invalid choice. Press Enter to continue.${NC}"
      read -r
      ;;
  esac

  echo ""
  echo -ne "  Press Enter to continue..."
  read -r
done
