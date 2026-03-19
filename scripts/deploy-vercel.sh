#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

SECRETS_ENV="${OPENCLAW_SECRETS_ENV:-$HOME/.openclaw/secrets/.env}"
CACHE_DIR="${NPM_CONFIG_CACHE:-$HOME/.openclaw/cache/npm-vercel}"

npm run build

if [[ -z "${VERCEL_TOKEN:-}" && -f "$SECRETS_ENV" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$SECRETS_ENV"
  set +a
fi

mkdir -p "$CACHE_DIR"

cmd=(npx --yes vercel deploy --prod --yes)
if [[ -n "${VERCEL_TOKEN:-}" ]]; then
  cmd+=(--token "$VERCEL_TOKEN")
fi

echo "deploy:vercel cache=$CACHE_DIR"
if [[ -n "${VERCEL_TOKEN:-}" ]]; then
  echo "deploy:vercel token=present"
else
  echo "deploy:vercel token=missing"
fi

exec env NPM_CONFIG_CACHE="$CACHE_DIR" "${cmd[@]}"
