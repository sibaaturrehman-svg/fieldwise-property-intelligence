#!/bin/zsh
set -eu
project_dir="${0:A:h}"
cd "$project_dir"

if command -v node >/dev/null 2>&1; then
  node_bin="$(command -v node)"
elif [[ -x "$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node" ]]; then
  node_bin="$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node"
else
  print "Node.js is missing. Install Node.js 24, then install the project dependencies with pnpm."
  exit 1
fi

if [[ ! -f node_modules/vite/bin/vite.js ]]; then
  print "Dependencies are missing. Run: pnpm install --frozen-lockfile"
  exit 1
fi

print "Fieldwise frontend: http://127.0.0.1:5173/"
print "Keep this terminal open. Press Control+C to stop."
exec "$node_bin" node_modules/vite/bin/vite.js --host 127.0.0.1 --port 5173 --strictPort
