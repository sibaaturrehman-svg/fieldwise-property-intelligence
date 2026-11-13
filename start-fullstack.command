#!/bin/zsh
# Local development only. Production needs a managed application server and TLS.
set -eu
setopt NO_BG_NICE
project_dir="${0:A:h}"
cd "$project_dir"

if [[ -n "${POSTGRES_DB:-}" || "${FIELDWISE_ENV:-local}" != "local" ]]; then
  print "This launcher is for the local SQLite workspace only. Use the backend deployment guide for a configured server database."
  exit 1
fi
if [[ ! -x backend/.venv/bin/python ]]; then
  print "Set up the backend environment first; see backend/README.md."
  exit 1
fi
if command -v node >/dev/null 2>&1; then
  node_bin="$(command -v node)"
elif [[ -x "$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node" ]]; then
  node_bin="$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node"
else
  print "Install Node.js 24 before starting this workspace."
  exit 1
fi
if [[ ! -f node_modules/vite/bin/vite.js ]]; then
  print "Install frontend dependencies with: pnpm install --frozen-lockfile"
  exit 1
fi

export FIELDWISE_DOCUMENT_SCAN_MODE=${FIELDWISE_DOCUMENT_SCAN_MODE:-development-bypass}
if [[ "$FIELDWISE_DOCUMENT_SCAN_MODE" == "development-bypass" ]]; then
  print "Synthetic local mode. File safety scanning is bypassed for this session."
fi
backend/.venv/bin/python backend/manage.py migrate --noinput
backend_pid=""
frontend_pid=""
cleanup() {
  if [[ -n "$frontend_pid" ]]; then kill "$frontend_pid" 2>/dev/null || true; fi
  if [[ -n "$backend_pid" ]]; then kill "$backend_pid" 2>/dev/null || true; fi
}
trap cleanup EXIT INT TERM
backend/.venv/bin/python backend/manage.py runserver 127.0.0.1:8000 --noreload &
backend_pid=$!
sleep 1
if ! kill -0 "$backend_pid" 2>/dev/null; then
  print "The backend could not start. Check whether port 8000 is already in use."
  exit 1
fi
print "Fieldwise signed-in workspace: http://127.0.0.1:5173/"
print "If you need an account, run setup-account.command in another terminal."
print "The offline demo is separate. This workspace begins empty and saves cases on this Mac."
print "Keep this terminal open. Press Control+C to stop both servers."
VITE_WORKSPACE_MODE=server "$node_bin" node_modules/vite/bin/vite.js --host 127.0.0.1 --port 5173 --strictPort &
frontend_pid=$!
wait "$frontend_pid"
