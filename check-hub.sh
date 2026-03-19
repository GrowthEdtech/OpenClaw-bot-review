#!/bin/zsh
ROOT="/Users/growtheducation/.openclaw/workspace/gm-office-hub"
PORT="${PORT:-3000}"
HOST="${HEALTHCHECK_HOST:-127.0.0.1}"
URL="${HEALTHCHECK_URL:-http://${HOST}:${PORT}}"
LABEL="${LAUNCHCTL_LABEL:-com.growtheducation.gm-office-hub}"
LOG="${HEALTHCHECK_LOG:-$ROOT/healthcheck.log}"
FIX_SCRIPT="$ROOT/scripts/fix-mac-native.sh"
OUT_FILE="${TMPDIR:-/tmp}/gm_hub_health.out"
PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

restart_service() {
  if [ -x "$FIX_SCRIPT" ]; then
    "$FIX_SCRIPT" >> "$LOG" 2>&1 || true
  fi
  launchctl kickstart -k gui/$(id -u)/$LABEL >> "$LOG" 2>&1 || true
}

TS=$(date '+%Y-%m-%d %H:%M:%S')
HTTP_CODE=$(curl -s -o "$OUT_FILE" -w "%{http_code}" --max-time 10 "$URL" || echo "000")

if [ "$HTTP_CODE" != "200" ]; then
  echo "[$TS] unhealthy url=$URL http=$HTTP_CODE -> restart" >> "$LOG"
  restart_service
  exit 0
fi

if ! grep -qi "<html" "$OUT_FILE" 2>/dev/null; then
  echo "[$TS] unhealthy url=$URL response-body -> restart" >> "$LOG"
  restart_service
  exit 0
fi

echo "[$TS] healthy url=$URL http=200" >> "$LOG"
