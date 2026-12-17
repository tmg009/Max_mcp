#!/usr/bin/env bash
# Developer bootstrap for a fresh clone. Offline: never contacts Maximo.
#
#   tools/bootstrap.sh        npm ci, type-check, unit tests, build
#
# Needs Node 18+ and npm. Creates .env from .env.example only if .env is missing
# (never overwrites it); you still fill in your own Maximo URL and key.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n== %s\n' "$1"; }

step "Node 18+"
command -v node > /dev/null || { echo "node not found; install Node 18+" >&2; exit 1; }
node -e 'process.exit(+process.versions.node.split(".")[0] >= 18 ? 0 : 1)' \
  || { echo "Node 18+ required, found $(node --version)" >&2; exit 1; }
node --version

step "Dependencies (npm ci)"
npm ci --no-audit --no-fund

step "Type check"
npm run -s type-check

step "Unit tests (integration tests need a live tenant and are skipped)"
npx jest tests/unit src --silent

step "Build"
npm run -s build

# Last, so unit tests never see it: some tests unset MAXIMO_HOST and dotenv would reload it.
step "Local .env"
if [ -f .env ]; then echo "kept existing .env"; else cp .env.example .env; echo "created .env from .env.example; fill in your values"; fi

cat <<'MSG'

Bootstrap OK.
Next:
  1. Edit .env (Maximo URL + API key). It is git-ignored.
  2. npm run dev              # start the MCP server from source
  3. See README.md for wiring it into Claude / other MCP clients.
MSG
