#!/bin/bash
# ============================================================
# Shared library for all lab exercises
# ============================================================

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BLUE='\033[0;34m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

# ask_task TASK_NUM TITLE COMMAND HINT EXPECTED_VAR
# Usage: ask_task 1 "Title" "command to run" "hint text" "$expected"
ask_task() {
  local num="$1"
  local title="$2"
  local cmd="$3"
  local hint="$4"
  local expected="$5"

  echo -e "  ${BOLD}${BLUE}┌─ TASK $num — $title${NC}"
  echo -e "  ${BOLD}│${NC}"
  echo -e "  ${BOLD}│${NC}  📋 Open a NEW terminal tab and run this command:"
  echo -e "  ${BOLD}│${NC}"
  echo -e "  ${BOLD}│${NC}  ${CYAN}${BOLD}  $cmd${NC}"
  echo -e "  ${BOLD}│${NC}"
  echo -e "  ${BOLD}│${NC}  ${DIM}💡 Hint: $hint${NC}"
  echo -e "  ${BOLD}│${NC}"
  echo -e "  ${BOLD}│${NC}  Then come back here and paste the OUTPUT below."
  echo -e "  ${BOLD}│${NC}  (type 'hint' to reveal the answer, 'skip' to skip)"
  echo -ne "  ${BOLD}└─${NC} ${BOLD}Your answer: ${NC}"

  read -r user_ans

  if [ "${user_ans,,}" = "hint" ]; then
    echo -e "     ${YELLOW}💡 Answer is: ${BOLD}$expected${NC}"
    echo -ne "     Try again → "
    read -r user_ans
  fi

  if [ "${user_ans,,}" = "skip" ]; then
    echo -e "     ${YELLOW}⏭  Skipped — answer was: ${BOLD}$expected${NC}"
    echo ""
    echo "skip"
    return
  fi

  echo "$user_ans"
}

check_answer() {
  local task="$1"
  local expected="$2"
  local actual="$3"
  local score_ref="$4"

  if [ "$actual" = "$expected" ] || [ "${actual,,}" = "${expected,,}" ]; then
    echo -e "  ${GREEN}✅ CORRECT! Well done!${NC}"
    eval "$score_ref=\$((\$$score_ref + 1))"
  elif [ "$actual" = "skip" ]; then
    echo -e "  ${YELLOW}⏭  Skipped${NC}"
  else
    echo -e "  ${RED}❌ Not quite — the answer was: ${BOLD}$expected${NC}"
    echo -e "  ${DIM}   Tip: Make sure you ran the command exactly as shown${NC}"
  fi
  echo ""
}

day_header() {
  local day_num="$1"
  local day_title="$2"
  clear
  echo -e "${CYAN}${BOLD}"
  echo "  ╔══════════════════════════════════════════════╗"
  printf "  ║   %-43s║\n" "DAY $day_num — $day_title"
  echo "  ╚══════════════════════════════════════════════╝"
  echo -e "${NC}"
  echo -e "  ${YELLOW}📖 HOW THIS WORKS:${NC}"
  echo -e "  ${YELLOW}  1. Read the command shown for each task${NC}"
  echo -e "  ${YELLOW}  2. Open a terminal and RUN that command${NC}"
  echo -e "  ${YELLOW}  3. Come back and TYPE the OUTPUT as your answer${NC}"
  echo -e "  ${YELLOW}  4. Type 'hint' to reveal the answer${NC}"
  echo -e "  ${YELLOW}  5. Type 'skip' to skip a task${NC}"
  echo ""
  echo -e "  ${DIM}Press Enter to begin...${NC}"
  read -r
}

day_results() {
  local score="$1"
  local total="$2"
  local day_key="$3"
  local lab_dir="$4"

  echo -e "${CYAN}${BOLD}"
  echo "  ╔══════════════════════════════════════════════╗"
  printf "  ║   📊 RESULTS: %d/%d correct%-24s║\n" "$score" "$total" ""
  echo "  ╚══════════════════════════════════════════════╝"
  echo -e "${NC}"

  local pct=$((score * 100 / total))
  if [ "$score" -eq "$total" ]; then
    echo -e "  ${GREEN}${BOLD}🌟 PERFECT SCORE! You nailed it!${NC}"
  elif [ "$score" -ge $((total * 8 / 10)) ]; then
    echo -e "  ${GREEN}🏆 Excellent work! Almost perfect!${NC}"
  elif [ "$score" -ge $((total / 2)) ]; then
    echo -e "  ${YELLOW}👍 Good effort! Review the ones you missed.${NC}"
  else
    echo -e "  ${RED}📖 Keep practicing — re-read the guide and try again.${NC}"
  fi
  echo ""

  python3 -c "
import json, datetime
try:
    with open('$lab_dir/progress.json') as f: p=json.load(f)
    p['days']['$day_key']['score']=$score
    p['days']['$day_key']['status']='completed' if $score>=$((total/2)) else 'attempted'
    p['last_active']=str(datetime.date.today())
    if not p['started']: p['started']=str(datetime.date.today())
    with open('$lab_dir/progress.json','w') as f: json.dump(p,f,indent=2)
except: pass
" 2>/dev/null
}
