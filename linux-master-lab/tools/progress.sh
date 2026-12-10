#!/bin/bash
# Progress Dashboard
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

clear
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════════╗"
echo "  ║         📊 LINUX MASTER LAB — PROGRESS       ║"
echo "  ╚══════════════════════════════════════════════╝"
echo -e "${NC}"

python3 << PYEOF
import json, os

lab = "$LAB_DIR"
with open(f"{lab}/progress.json") as f:
    p = json.load(f)

days = p["days"]
total_score = sum(d["score"] for d in days.values())
max_score   = p["max_score"]
completed   = sum(1 for d in days.values() if d["status"] == "completed")
attempted   = sum(1 for d in days.values() if d["status"] == "attempted")
pending     = sum(1 for d in days.values() if d["status"] == "pending")
total_days  = len(days)

print(f"  User       : {p['user']}")
print(f"  Started    : {p['started'] or 'Not started yet'}")
print(f"  Last Active: {p['last_active'] or 'Never'}")
print()

bar_len = 30
filled = int(bar_len * completed / total_days)
bar = "█" * filled + "░" * (bar_len - filled)
pct = int(completed * 100 / total_days)
print(f"  Overall Progress: [{bar}] {pct}%")
print(f"  Score: {total_score}/{max_score} points")
print()

print("  ─────────────────────────────────────────────")
print(f"  {'DAY':<6} {'TOPIC':<25} {'STATUS':<12} {'SCORE'}")
print("  ─────────────────────────────────────────────")

icons = {"completed": "✅", "attempted": "🔄", "pending": "⬜"}
for key, day in days.items():
    icon = icons.get(day["status"], "⬜")
    name = day["name"]
    status = day["status"].upper()
    score = f"{day['score']}/{day['max']}"
    print(f"  {key:<6} {name:<25} {icon} {status:<10} {score}")

print()
print(f"  ✅ Completed: {completed}  🔄 Attempted: {attempted}  ⬜ Pending: {pending}")
print("  ─────────────────────────────────────────────")

if completed == total_days:
    print()
    print("  🎉 CONGRATULATIONS! You completed all 14 days!")
    print("  You are a Linux Master! 🐧👑")
elif completed >= 7:
    print()
    print("  🔥 You're halfway there! Keep going!")
elif completed >= 3:
    print()
    print("  💪 Good progress! Stay consistent!")
else:
    print()
    print("  🚀 Just getting started! Do Day 01 today!")
PYEOF
