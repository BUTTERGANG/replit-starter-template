# Replit Agent Reference — quick commands & patterns

Condensed reference for when an agent inside a Replit project needs to wire up
the standard platform setup. Read this file top-to-bottom, then apply what's
relevant.

---

## Relationship to AGENT-PLAYBOOK

This repo is the **Replit-specific companion** to the
[AGENT-PLAYBOOK](https://github.com/BUTTERGANG/AGENT-PLAYBOOK).

| What | Where |
|---|---|
| Replit config files, scripts, templates | **This repo** (replit-starter-template) |
| Full lessons log (30+ quick fixes, 20+ ADRs) | AGENT-PLAYBOOK Phase 5 |
| 5-phase build checklist | AGENT-PLAYBOOK Phase 1–5 |
| Auth, scraping, multi-agent patterns | AGENT-PLAYBOOK reference sections |

**Before starting any new Replit project, read the AGENT-PLAYBOOK Phase 5
Lessons Log** — it has real fixes for deployment, database, CORS, scraping,
and auth failures that hit every project at some point.

---

## 1. Claude Code + Hermes persistence

**Problem:** `/home/runner` is ephemeral overlay fs. Only `workspace/` persists.
`~/.local/bin/claude` symlink dies on restart. `~/.bashrc` is a `/nix/store` symlink.

**Fix — two independent layers:**

**Layer A — `replit.toml [env]`** (picked up by Replit on every boot):
```toml
[env]
CLAUDE_CONFIG_DIR = "/home/runner/workspace/.local/state/claude"
HERMES_CONFIG_DIR = "/home/runner/workspace/.local/state/hermes"
PATH = "/home/runner/workspace/.local/bin:/home/runner/workspace/node_modules/.bin:$PATH"
```

**Layer B — `.config/bashrc`** (sourced by Nix's replit-bashrc for interactive shells):
```bash
export CLAUDE_CONFIG_DIR="${HOME}/workspace/.local/state/claude"
export HERMES_CONFIG_DIR="${HOME}/workspace/.local/state/hermes"
export PATH="${HOME}/workspace/.local/bin:${HOME}/workspace/node_modules/.bin:${PATH}"
```

**Boot script** (`scripts/boot.sh`) — run on every container wake:
```bash
curl -sL https://claude.ai/install.sh | bash
curl -fsSL https://hermes-agent.sh/install.sh | bash
```

**Workflow for `.replit`** — run boot.sh as the first task:
```toml
[[workflows.workflow]]
name = "Setup dependencies"
author = "agent"
[[workflows.workflow.tasks]]
task = "shell.exec"
args = "bash scripts/boot.sh"
```

---

## 2. Port binding

**Rule:** Always read `$PORT` from env. Never hardcode `5000`.

Python:
```python
PORT = int(os.environ.get("PORT", 5000))
```

Node:
```js
const PORT = process.env.PORT || 5000;
```

Bind to `0.0.0.0` so Replit preview can reach it.

**⚠️ Preview port 5000 is THE preview port.** Replit's web preview pane only
shows traffic on port 5000. Your app can run on another port, but the preview
won't show it. Map your app's port to the preview via `[[ports]]` in `.replit`:
```toml
[[ports]]
localPort = 5000
externalPort = 80
```

---

## 3. CORS — allow Replit domains

Let through `*.replit.dev`, `*.replit.app`, `*.user.repl.co`, plus localhost.

**Use `endsWith` (not `includes`) to prevent CORS bypass** via fake subdomains
like `evil.com?replit.dev` (pattern from WeddingOS / WEDDINGTIMELINE):

Python (FastAPI):
```python
ALLOWED_ORIGINS = [
    f"https://{os.environ.get('REPLIT_DEV_DOMAIN', '')}",
    "https://*.replit.dev",
    "https://*.replit.app",
    "https://*.user.repl.co",
    "http://127.0.0.1",
    "http://localhost",
]
app.add_middleware(CORSMiddleware, allow_origins=[o for o in ALLOWED_ORIGINS if o], ...)
```

---

## 4. Lockfile registry rewrite (critical for Node.js)

**Problem:** When importing a Replit-origin repo, `pnpm-lock.yaml` or
`package-lock.json` has `package-firewall.replit.local` URLs. These fail
with `EAI_AGAIN` on any machine outside Replit.

**Fix:** Rewrite before running `npm ci` / `pnpm install`:
```bash
# npm
sed -i 's|package-firewall.replit.local|registry.npmjs.org|g' package-lock.json

# pnpm
sed -i 's|package-firewall.replit.local|registry.npmjs.org|g' pnpm-lock.yaml
```

This is a **one-time fix** per lockfile — commit the rewritten lockfile.
If you re-import from Replit, the URLs come back and you need to re-rewrite.

---

## 5. SITE_URL in production deployments

**Problem:** Env vars set in `.replit`'s `[deployment]` section do NOT actually
reach the production build. The `[deployment.run]` command runs in a clean
environment. So `SITE_URL` or `PORT` set there can be silently absent in prod,
causing live Stripe sessions to redirect buyers to a dev URL.

**Fix:** Set production env vars in `artifact.toml` or pass them explicitly in
the deploy command. As a safety net, warn at boot when `NODE_ENV=production`
and a required URL var is unset:
```js
if (process.env.NODE_ENV === 'production' && !process.env.SITE_URL) {
  console.warn('WARNING: SITE_URL is unset in production — links will be broken');
}
```

---

## 6. Autoscale vs VM deployment

| Target | `.replit` config | Use case |
|---|---|---|
| **Autoscale** | `[deployment]` with `build` + `run` + `deploymentTarget = "autoscale"` | Production apps, always up, auto-scaling |
| **VM** | Just `run = "..."` at top level | Dev/experimental, persists filesystem |

Autoscale is ephemeral — SQLite doesn't survive. Use Neon. VM preserves
filesystem across restarts but not across region moves.

---

## 7. `.replit` vs `replit.toml` split

| File | Purpose |
|---|---|
| `.replit` | Workflow definitions, nix modules/packages, port mappings, agent config |
| `replit.toml` | `[run]` command, `[env]` vars, `[deployment]` build/run, `[git]` ignore |

---

## 8. `replit.nix` (when you need system deps)

```nix
{ pkgs }: {
  deps = [
    pkgs.chromium    # for Playwright
    pkgs.libxcrypt   # for psycopg2
  ];
}
```

For Chromium, also run `python -m playwright install chromium --with-deps` in
the build step.

**Note:** When you use `modules` in `.replit` (e.g., `modules = ["python-3.12"]`),
you don't need `replit.nix` for language runtimes. Use `replit.nix` only for
system packages that pip/npm can't provide.

---

## 9. `.gitignore` defaults

```gitignore
# Python
.venv/ __pycache__/ *.pyc
# Node
node_modules/
# Persisted tools
.local/ .replit-tools/
# Database
*.db *.sqlite3
# Environment (Replit uses Secrets, not .env)
.env
# Replit auto-generated
generated-icon.png
# Build artifacts
dist/ .next/ out/
```

---

## 10. Design DNA defaults

Do not strip these from any app:

```css
:root { color-scheme: dark; }
```

- **Micro-animations** gated behind `@media (prefers-reduced-motion: no-preference)`
- **Container queries** for component-level responsive layout
- **Fluid type** via `clamp(1rem, 2.5vw, 1.8rem)`
- **Scroll-triggered reveals** via IntersectionObserver
- **Focus rings** via `:focus-visible { outline: 2px solid accent; }`
- **Icon governance:** Custom SVGs for visible UI surfaces, library icons only
  for utilities (prevents the stock-template look)

---

## 11. Cross-app proxy pattern

Every BU-TTERGANG app reads these from Secrets:
- `PROXY_API_URL` — shared proxy endpoint
- `PROXY_API_TOKEN` — shared auth token

See `app/proxy.py` in the template for the full client class.

---

**Reference repo:** https://github.com/BUTTERGANG/replit-starter-template
**Full lessons & architecture decisions:** https://github.com/BUTTERGANG/AGENT-PLAYBOOK