#!/bin/zsh
set -eu
project_dir="${0:A:h}"
cd "$project_dir"
if [[ -n "${POSTGRES_DB:-}" || "${FIELDWISE_ENV:-local}" != "local" ]]; then
  print "This account setup is for the local SQLite workspace only."
  exit 1
fi
if [[ ! -x backend/.venv/bin/python ]]; then
  print "Set up the backend environment first; see backend/README.md."
  exit 1
fi
backend/.venv/bin/python backend/manage.py migrate --noinput
print "Create a local Fieldwise account. Password input will be hidden."
print "Use the same organization and branch names for colleagues working together."
print "For a complete review, create an engineer account and a separate reviewer account."
exec backend/.venv/bin/python backend/manage.py bootstrap_workspace
