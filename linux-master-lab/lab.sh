#!/bin/bash
# ============================================================
# 🧪 Linux Master Lab — Interactive Menu
# ============================================================

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

banner() {
  clear
  echo -e "${CYAN}${BOLD}"
  echo "  ██╗     ██╗███╗   ██╗██╗   ██╗██╗  ██╗    ██╗      █████╗ ██████╗ "
  echo "  ██║     ██║████╗  ██║██║   ██║╚██╗██╔╝    ██║     ██╔══██╗██╔══██╗"
  echo "  ██║     ██║██╔██╗ ██║██║   ██║ ╚███╔╝     ██║     ███████║██████╔╝"
  echo "  ██║     ██║██║╚██╗██║██║   ██║ ██╔██╗     ██║     ██╔══██║██╔══██╗"
  echo "  ███████╗██║██║ ╚████║╚██████╔╝██╔╝ ██╗    ███████╗██║  ██║██████╔╝"
  echo "  ╚══════╝╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚═╝  ╚═╝    ╚══════╝╚═╝  ╚═╝╚═════╝ "
  echo -e "${NC}"
  echo -e "${YELLOW}  🐧 Linux Master Lab — Kali Linux Practice Environment${NC}"
  echo -e "${BLUE}  ════════════════════════════════════════════════════${NC}"
  echo ""
}

show_progress() {
  if command -v python3 &>/dev/null && [ -f "$LAB_DIR/progress.json" ]; then
    python3 -c "
import json, sys
with open('$LAB_DIR/progress.json') as f:
    p = json.load(f)
days = p['days']
completed = sum(1 for d in days.values() if d['status'] == 'completed')
total = len(days)
score = sum(d['score'] for d in days.values())
max_score = p['max_score']
bar_len = 30
filled = int(bar_len * completed / total)
bar = '█' * filled + '░' * (bar_len - filled)
print(f'  Progress: [{bar}] {completed}/{total} days')
print(f'  Score:    {score}/{max_score} points')
"
  fi
  echo ""
}

main_menu() {
  banner
  show_progress
  echo -e "${BOLD}  📚 SELECT A DAY TO PRACTICE:${NC}"
  echo ""
  echo -e "  ${GREEN}[ 1]${NC}  Day 01 — Navigation & File System"
  echo -e "  ${GREEN}[ 2]${NC}  Day 02 — File Operations"
  echo -e "  ${GREEN}[ 3]${NC}  Day 03 — Permissions & Ownership"
  echo -e "  ${GREEN}[ 4]${NC}  Day 04 — Text Processing"
  echo -e "  ${GREEN}[ 5]${NC}  Day 05 — Process Management"
  echo -e "  ${GREEN}[ 6]${NC}  Day 06 — Networking"
  echo -e "  ${GREEN}[ 7]${NC}  Day 07 — Shell Scripting"
  echo -e "  ${GREEN}[ 8]${NC}  Day 08 — SSH & Remote Access"
  echo -e "  ${GREEN}[ 9]${NC}  Day 09 — Web & HTTP Tools"
  echo -e "  ${GREEN}[10]${NC}  Day 10 — Cryptography & Hashing"
  echo -e "  ${GREEN}[11]${NC}  Day 11 — Binary Analysis"
  echo -e "  ${GREEN}[12]${NC}  Day 12 — Privilege Escalation Recon"
  echo -e "  ${GREEN}[13]${NC}  Day 13 — Firewall & iptables"
  echo -e "  ${GREEN}[14]${NC}  Day 14 — Forensics & Log Analysis"
  echo ""
  echo -e "  ${YELLOW}[ c]${NC}  CTF Challenges"
  echo -e "  ${YELLOW}[ p]${NC}  View Progress Dashboard"
  echo -e "  ${YELLOW}[ r]${NC}  Quick Reference Cheat Sheet"
  echo -e "  ${RED}[ q]${NC}  Quit"
  echo ""
  echo -ne "  ${BOLD}Enter choice: ${NC}"
  read -r choice

  case "$choice" in
    1)  launch_day "day-01-navigation" ;;
    2)  launch_day "day-02-files" ;;
    3)  launch_day "day-03-permissions" ;;
    4)  launch_day "day-04-text" ;;
    5)  launch_day "day-05-processes" ;;
    6)  launch_day "day-06-networking" ;;
    7)  launch_day "day-07-scripting" ;;
    8)  launch_day "day-08-ssh" ;;
    9)  launch_day "day-09-web" ;;
    10) bash "$LAB_DIR/day-10-crypto/menu.sh"; main_menu ;;
    11) launch_day "day-11-binary" ;;
    12) launch_day "day-12-privesc" ;;
    13) launch_day "day-13-firewall" ;;
    14) launch_day "day-14-forensics" ;;
    c|C) launch_challenges ;;
    p|P) bash "$LAB_DIR/tools/progress.sh"; read -p "  Press Enter..." ;;
    r|R) less "$LAB_DIR/tools/cheatsheet.txt" ;;
    q|Q) echo -e "\n  ${GREEN}Keep practicing! 💪${NC}\n"; exit 0 ;;
    *) main_menu ;;
  esac
}

launch_day() {
  local day_dir="$LAB_DIR/$1"
  if [ -f "$day_dir/exercise.sh" ]; then
    clear
    bash "$day_dir/exercise.sh"
    echo ""
    read -p "  Press Enter to return to menu..."
    main_menu
  else
    echo -e "\n  ${RED}Exercise not found: $day_dir/exercise.sh${NC}"
    read -p "  Press Enter..."
    main_menu
  fi
}

launch_challenges() {
  clear
  echo -e "${CYAN}${BOLD}  🏆 CTF-STYLE CHALLENGES${NC}"
  echo -e "${BLUE}  ═══════════════════════${NC}"
  echo ""
  ls "$LAB_DIR/challenges/"*.sh 2>/dev/null | while read -r f; do
    echo -e "  ${YELLOW}→${NC} $(basename "$f" .sh)"
  done
  echo ""
  echo -ne "  Enter challenge name (or 'back'): "
  read -r ch
  [ "$ch" = "back" ] && main_menu
  if [ -f "$LAB_DIR/challenges/${ch}.sh" ]; then
    bash "$LAB_DIR/challenges/${ch}.sh"
    read -p "  Press Enter to return..."
  fi
  main_menu
}

# Start
main_menu
