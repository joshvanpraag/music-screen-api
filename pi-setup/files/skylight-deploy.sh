#!/bin/bash
# Run by cron every 2 min (and by skylight's tools/ship-live.sh right after a live ship).
# Keeps ~/skylight on the "live" branch from GitHub. Only "live" reaches the kitchen screen;
# Claude's day-to-day work goes to "main" and moves to "live" only when Josh types "live".
# Matches "live" exactly (reset, not pull), so rolling back to an older version also works.
# Git-ignored files (secrets.json, settings, prompts) are never touched.
# Reinstalls packages when they changed, and restarts the app when server code changed.
# Logs only when something changes, with the time.
LOG=/home/pi/skylight-deploy.log
cd /home/pi/skylight || exit 1
git fetch -q origin live >> "$LOG" 2>&1 || { echo "$(date '+%F %T') fetch failed" >> "$LOG"; exit 1; }
before=$(git rev-parse HEAD)
after=$(git rev-parse origin/live)
[ "$before" = "$after" ] && exit 0
echo "$(date '+%F %T') ${before:0:7} -> ${after:0:7}" >> "$LOG"
git checkout -q -f -B live origin/live >> "$LOG" 2>&1 || exit 1
changed=$(git diff --name-only "$before" "$after")
if echo "$changed" | grep -qE '^package(-lock)?\.json$'; then
  npm install --silent >> "$LOG" 2>&1
fi
if echo "$changed" | grep -qE '^(server\.js|package(-lock)?\.json)$'; then
  /usr/local/bin/pm2 restart skylight >> "$LOG" 2>&1
fi
