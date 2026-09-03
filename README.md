# Replit Starter Template

**Reference repo for AI agents setting up Replit projects.**

When you import a project into Replit, tell the agent to reference this repo
for the standard BU-TTERGANG setup. The agent reads the configs, scripts, and
patterns here and applies them to whatever project you just imported.

Covers the friction points hit across Earl's Auction House, the shoe price
tracker, and Thrift Lens — Claude Code/Hermes persistence, port binding,
Neon DB, CORS, cross-app proxy, and design DNA.

## Quick start for agents

If you're an AI agent setting up a Replit project, read this file first:

➡️ **[REPLIT-AGENT-REFERENCE.md](./REPLIT-AGENT-REFERENCE.md)** — condensed commands and patterns, one-page reference

Then read **[AGENTS.md](./AGENTS.md)** for the architectural rationale.

## What it includes

| Layer | What it solves |
|---|---|
| **Claude Code + Hermes persistence** | Two-layer approach: `replit.toml [env]` PATH + `.config/bashrc`. Survives container restarts. No more re-entering API keys. |
| **`$PORT` env var** | Apps bind to `$PORT` (Replit's dynamic port), never hardcoded `5000`. Avoids clashes with Claude Code test servers. |
| **Neon DB provisioning** | `scripts/setup-db.sh` — runs at creation, creates `app_config` table, documents dev/prod branch split. |
| **Cross-app proxy module** | Consistent `PROXY_API_URL` + `PROXY_API_TOKEN` pattern used across the BU-TTERGANG ecosystem. Ready-to-import client in each variant. |
| **Design DNA** | Dark mode forced (`color-scheme: dark`), container queries, fluid `clamp()` type, `@media (prefers-reduced-motion: no-preference)` micro-animations, WCAG AA+ contrast. |
| **CORS pre-configured** | Allows `*.replit.dev`, `*.replit.app`, `*.user.repl.co`, plus localhost — works in both editor preview and production deploy. |

## Variants

| Variant | Stack | When to use |
|---|---|---|
| `python-fastapi` | FastAPI + httpx + psycopg2 + Jinja2 | API servers, scrapers, data dashboards |
| `node-express` | Express.js + CORS | Lightweight API, webhook handlers |
| `node-nextjs` | Next.js App Router | Full-stack React apps, marketing sites |

## Usage

### 1. Scaffold a new project

```bash
git clone https://github.com/BUTTERGANG/replit-starter-template.git
cd replit-starter-template
bash scaffold.sh my-new-app python-fastapi
cd my-new-app
```

### 2. Run the boot script (one-time per container wake)

```bash
bash scripts/boot.sh
```

Installs Claude Code + Hermes into persisted paths. Run this whenever Replit restarts your container.

### 3. Import to Replit

- Go to **replit.com → Create Repl → Import from GitHub**
- Paste your repo URL
- Set Secrets in the Replit GUI:
  - `DATABASE_URL` — Neon connection string (production branch)
  - `DATABASE_URL_DEV` — Neon dev branch (optional but recommended)
  - `PROXY_API_URL` — shared proxy endpoint (optional)
  - `PROXY_API_TOKEN` — shared proxy auth (optional)

### 4. Setup database

```bash
bash scripts/setup-db.sh
```

### 5. Run

Hit **Run** in Replit — the default workflow installs deps, starts the boot script, and launches the app on `$PORT`.

## Project structure

```
my-app/
├── replit.toml            # Replit config (env, deploy, git, ports)
├── .replit                # Workflow definitions + nix deps (when needed)
├── .config/
│   └── bashrc             # Shell env persistence for interactive terminals
├── scripts/
│   ├── boot.sh            # Claude Code + Hermes installer
│   └── setup-db.sh        # Neon DB provisioning
├── app/                   # Application code (variant-specific)
│   ├── main.py            # FastAPI entry point (or src/index.js)
│   ├── proxy.py           # Shared proxy client
│   └── static/
│       └── css/
│           └── base.css   # Design DNA styles
└── requirements.txt       # or package.json / pyproject.toml
```

## Design DNA principles

Each app should keep its own visual identity — the template provides defaults that are intentionally not "just another generic framework UI":

- **Micro-animations, not flash** — subtle hover lift, focus glow, scroll-triggered fade-in. No parallax, no confetti.
- **Container queries** — components adapt independently of page layout.
- **Fluid type** — `clamp()` scaling so nothing breaks at any viewport.
- **Accessible** — forced dark mode, WCAG AA+ contrast, `:focus-visible` rings.
- **Respects reduced motion** — all animation wrapped in `@media (prefers-reduced-motion: no-preference)`.

## The shared proxy pattern

Used across Earl's, shoe tracker, and Thrift Lens. Every app reads `PROXY_API_URL` and `PROXY_API_TOKEN` from secrets and calls the shared proxy with the same auth. This template ships the proxy client pre-built in each variant.

## Troubleshooting

**Claude Code missing after restart?**
→ `bash scripts/boot.sh` re-runs the installer. The two-layer persistence (env PATH + bashrc) covers both workflow-mode and interactive shells.

**Port 5000 already in use?**
→ Your app reads `$PORT`, not `5000`. Check Replit's assigned port in the Console output. Claude Code's dev server also picks a random port.

**Database connection failed?**
→ `scripts/setup-db.sh` tests the connection and prints diagnostics. Make sure `DATABASE_URL` is in Replit Secrets (not in `.env` or the code).