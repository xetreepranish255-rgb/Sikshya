#!/usr/bin/env bash
# Runs the migrations and access checks on a throwaway database.
# Needs a local Postgres 15+ and rights to create databases (uses PGHOST, PGUSER, PGPORT if set).
set -euo pipefail
cd "$(dirname "$0")/.."
db="shiksha_test_$$"
createdb "$db"; trap 'dropdb --if-exists "$db"' EXIT
run() { psql -X -q -v ON_ERROR_STOP=1 -d "$db" "$@"; }
run -f tests/00_local_shim.sql
for f in migrations/*.sql; do run -1 -f "$f"; done
run -t -f tests/access_test.sql 2>&1 | grep -vE '^\s*$' | sed -E 's/^.*NOTICE: +//'
