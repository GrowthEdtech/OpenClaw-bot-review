#!/bin/zsh
cd /Users/growtheducation/.openclaw/workspace/gm-office-hub || exit 1
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export PORT="${PORT:-3000}"
export HOSTNAME="${HOSTNAME:-0.0.0.0}"
export NODE_ENV="${NODE_ENV:-production}"
export LOCAL_DASHBOARD="${LOCAL_DASHBOARD:-1}"

if [ -x ./scripts/fix-mac-native.sh ]; then
  ./scripts/fix-mac-native.sh || exit 1
fi

needs_build=0

if [ ! -f .next/standalone/server.js ]; then
  needs_build=1
elif [ ! -f .next/BUILD_ID ]; then
  needs_build=1
elif find app lib public -type f -newer .next/standalone/server.js | grep -q . 2>/dev/null; then
  needs_build=1
elif [ next.config.mjs -nt .next/standalone/server.js ] || [ package.json -nt .next/standalone/server.js ] || [ package-lock.json -nt .next/standalone/server.js ]; then
  needs_build=1
fi

if [ "$needs_build" -eq 1 ]; then
  npm run build || exit 1
fi

# Next standalone output does not include static/public by default.
# Ensure the standalone server can serve asset files.
if [ -d .next/static ]; then
  mkdir -p .next/standalone/.next
  rm -rf .next/standalone/.next/static
  cp -R .next/static .next/standalone/.next/
fi

if [ -d public ]; then
  mkdir -p .next/standalone
  rm -rf .next/standalone/public
  cp -R public .next/standalone/
fi

# Verify critical standalone assets exist before starting.
if [ ! -d .next/standalone/.next/static/chunks ]; then
  echo "ERROR: standalone static chunks missing after sync" >&2
  exit 1
fi

# Probe for at least one JS and one CSS asset.
JS_COUNT=$(find .next/standalone/.next/static/chunks -maxdepth 1 -type f -name '*.js' | wc -l | tr -d ' ')
CSS_COUNT=$(find .next/standalone/.next/static/chunks -maxdepth 1 -type f -name '*.css' | wc -l | tr -d ' ')
if [ "${JS_COUNT:-0}" -eq 0 ]; then
  echo "ERROR: no standalone JS chunks found" >&2
  exit 1
fi
if [ "${CSS_COUNT:-0}" -eq 0 ]; then
  echo "ERROR: no standalone CSS chunks found" >&2
  exit 1
fi

echo "Standalone assets ready: js=$JS_COUNT css=$CSS_COUNT"
exec node .next/standalone/server.js
