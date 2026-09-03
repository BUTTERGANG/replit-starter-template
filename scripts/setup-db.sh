#!/usr/bin/env bash
# ────────────────────────────────────────────
# Setup Neon Database — run once at project creation
# Checks for DATABASE_URL in Replit Secrets, creates dev/prod
# branches, and seeds the shared app_config table.
# ────────────────────────────────────────────

set -euo pipefail

log() { echo "[setup-db] $*"; }
die() { echo "[setup-db] ERROR: $*" >&2; exit 1; }

DATABASE_URL="${DATABASE_URL:-}"

if [ -z "$DATABASE_URL" ]; then
  cat <<'HELP'
┌──────────────────────────────────────────────────────────┐
│  No DATABASE_URL found.                                  │
│                                                          │
│  1. Go to https://console.neon.tech                      │
│  2. Create a project → copy the connection string        │
│  3. In Replit, add it as a Secret:                       │
│     Name: DATABASE_URL                                   │
│     Value: postgres://user:pass@ep-xxx.us-east-2.aws... │
│                                                          │
│  4. Re-run this script after adding the secret           │
│                                                          │
│  Pro tip: Create TWO branches in Neon:                   │
│    - main  → production DATABASE_URL                     │
│    - dev   → DATABASE_URL_DEV (separate Secret)          │
│                                                          │
│  Schema migrations and seeds below are for reference.    │
└──────────────────────────────────────────────────────────┘
HELP
  exit 0
fi

log "DATABASE_URL found — connecting..."

# ── Test the connection ──
if command -v psql &>/dev/null; then
  psql "$DATABASE_URL" -c "SELECT 1 AS connected;" || die "connection failed"
else
  log "psql not available — install with: apt-get install -y postgresql-client"
  log "trying via python..."
  python3 -c "
import os, sys
try:
    import psycopg2
    conn = psycopg2.connect(os.environ['DATABASE_URL'])
    cur = conn.cursor()
    cur.execute('SELECT 1 AS connected')
    print(f'connected: {cur.fetchone()}')
    cur.close()
    conn.close()
except Exception as e:
    print(f'ERROR: {e}', file=sys.stderr)
    sys.exit(1)
" || die "Python connection failed"
fi

log "Database connection OK"

# ── Create shared app_config table ──
# Used by the cross-app proxy pattern
python3 -c "
import os, json, sys
try:
    import psycopg2
    conn = psycopg2.connect(os.environ['DATABASE_URL'])
    cur = conn.cursor()

    cur.execute('''
        CREATE TABLE IF NOT EXISTS app_config (
            key   TEXT PRIMARY KEY,
            value TEXT NOT NULL,
            description TEXT DEFAULT ''
        );
    ''')

    # Seed defaults (override via Secrets)
    defaults = {
        'app_name': 'my-replit-app',
        'app_version': '0.1.0',
        'proxy_api_url': '',
        'proxy_api_token': '',
    }

    for key, value in defaults.items():
        cur.execute('''
            INSERT INTO app_config (key, value, description)
            VALUES (%s, %s, %s)
            ON CONFLICT (key) DO NOTHING;
        ''', (key, value, f'Default {key}'))

    conn.commit()
    cur.close()
    conn.close()
    print('app_config table ready')
except Exception as e:
    print(f'ERROR: {e}', file=sys.stderr)
    sys.exit(1)
"

log "=== setup-db complete ==="
echo ""
echo "Next steps:"
echo "  1. Set DATABASE_URL in Replit Secrets (production branch)"
echo "  2. Set DATABASE_URL_DEV for development (dev branch)"
echo "  3. Run your first migration"