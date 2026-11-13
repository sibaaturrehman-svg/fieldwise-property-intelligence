#!/bin/sh
set -eu
project_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
python_path="$project_dir/backend/.venv/bin/python"
if [ ! -x "$python_path" ]; then
  echo 'Set up the backend virtual environment from README.md first.' >&2
  exit 2
fi
pg_bin=${1:-}
if [ -z "$pg_bin" ] && command -v pg_config >/dev/null 2>&1; then
  pg_bin=$(pg_config --bindir)
fi
if [ -z "$pg_bin" ] || [ ! -x "$pg_bin/initdb" ] || [ ! -x "$pg_bin/pg_ctl" ]; then
  echo 'Supply the bin directory of a trusted PostgreSQL server installation:' >&2
  echo './verify-postgres.command /absolute/path/to/postgres/bin' >&2
  exit 2
fi
exec "$python_path" "$project_dir/scripts/postgres-check.py" --pg-bin "$pg_bin"
