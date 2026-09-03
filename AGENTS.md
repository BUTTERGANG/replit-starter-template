# Replit Starter Template — AGENTS.md

## Why this template exists

Every new Replit project re-solves the same problems:
1. Claude Code / Hermes disappear after a container restart
2. Port 5000 clashes between Claude Code test servers and the real app
3. Neon DB setup is deferred until "later" — which means data drift when it's finally split into dev/prod
4. AI-generated apps all look the same because no one ships design defaults
5. The proxy/shared-auth pattern (used across Earl's, shoe tracker, Thrift Lens) gets rediscovered each time

This template bakes all the solutions in from day one.

## Architecture decisions

### Two config files: `.replit` (legacy compat) + `replit.toml` (newer, cleaner)

Replit supports both. `.replit` exposes workflow definitions, nix packages, and port mappings. `replit.toml` is cleaner for environment config and git ignores. We ship both where they each shine — `replit.toml` for the env/deployment contract, `.replit` (or `replit.nix`) for system deps when needed.

We follow the pattern established by SALES-BOT (which has both) and used across weightlifting-equipment, WeddingOS, gear-rental.

### Claude Code + Hermes persistence

The core problem from weightlifting-equipment's AGENTS.md:

> `/home/runner` is an ephemeral overlay fs. Only `/home/runner/workspace` persists.
> `~/.local/bin/claude` symlink doesn't survive restart.
> `~/.bashrc` is a symlink into `/nix/store` — never edit it directly.

Two-layer solution (borrowed from weightlifting-equipment + DATAtools):

1. **Layer 1 (env-based):** `replit.toml`'s `[env]` block sets `PATH` and `CLAUDE_CONFIG_DIR` to workspace-persisted paths. Replit rebuilds `/run/replit/env/latest` from this on every boot.
2. **Layer 2 (bashrc):** `workspace/.config/bashrc` — Nix's `replit-bashrc` sources it for interactive shells. Same env vars, independent of the `.replit` env pipeline.

The boot script (`scripts/boot.sh`) creates the persisted symlinks and installs/upgrades both CLIs.

### Port handling

Apps read their port from `$PORT` env var (auto-set by Replit's `run` command at deploy time), with `$REPLIT_DEV_DOMAIN` awareness for CORS in dev mode. The template maps localPort → externalPort in `[[ports]]` blocks.

### Neon DB provisioning

The template ships with a `scripts/setup-db.sh` that:
1. Checks for `DATABASE_URL` in Replit Secrets
2. If absent, prints instructions for creating a Neon project
3. Creates dev/prod database branches (post-mvp)
4. Seeds a shared `app_config` table for cross-app proxy integration

### Design DNA

Default CSS/SCSS that enforces:
- `color-scheme: dark` forced dark mode
- Container queries for component-level responsiveness
- `@media (prefers-reduced-motion: no-preference)` micro-animations on hover/focus/scroll-reveal
- Fluid type scaling (`clamp()`)
- WCAG AA+ contrast ratios

### Cross-app integration

The shared proxy pattern: `PROXY_API_URL` + `PROXY_API_TOKEN` in Replit Secrets, consumed by all apps in the ecosystem. The template includes the proxy client module.

## How it works

```
Import this repo as a Replit template
   │
   ▼
Container boots → runs boot.sh (onBoot / replit.toml hooks)
   │
   ├── Installs Claude Code (persisted path)
   ├── Installs Hermes (persisted path)
   ├── Creates .config/bashrc for env persistence
   └── Checks for DATABASE_URL secret
   │
   ▼
Dev starts → app binds to $PORT
   │
   └── API server (FastAPI / Express / Next.js)
   └── UI with dark-mode + micro-animations defaults
   └── Proxy client ready for cross-app calls
```