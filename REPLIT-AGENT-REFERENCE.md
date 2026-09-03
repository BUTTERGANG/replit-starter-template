# Replit Agent Reference — quick commands & patterns

Condensed reference for when an agent inside a Replit project needs to wire up
the standard setup. Read this file top-to-bottom, then apply what's relevant.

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
# Symlinks land in workspace/.local/bin/ — already on PATH via layers A+B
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

## 3. CORS (allow Replit domains)

Let through `*.replit.dev`, `*.replit.app`, `*.user.repl.co`, plus localhost.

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

## 4. Neon DB

- Set `DATABASE_URL` in Replit Secrets (production branch)
- Optionally `DATABASE_URL_DEV` for dev branch
- `scripts/setup-db.sh` tests connection and creates `app_config` table
- Never write schema changes directly to production — test on dev first

## 5. Cross-app proxy pattern

Every BU-TTERGANG app reads these from Secrets:
- `PROXY_API_URL` — shared proxy endpoint
- `PROXY_API_TOKEN` — shared auth token

Python client (`app/proxy.py`):
```python
import os, httpx
PROXY_API_URL = os.environ.get("PROXY_API_URL", "")
PROXY_API_TOKEN = os.environ.get("PROXY_API_TOKEN", "")

class ProxyClient:
    def __init__(self):
        self._client = httpx.AsyncClient(
            base_url=PROXY_API_URL,
            headers={"Authorization": f"Bearer {PROXY_API_TOKEN}"},
        )
    async def get(self, path): ...
    async def post(self, path): ...
```

## 6. Design DNA defaults

Do not strip these from any app:

```css
:root { color-scheme: dark; }
/* Dark bg, light text, accent colors, WCAG AA+ contrast */
```

- **Micro-animations** gated behind `@media (prefers-reduced-motion: no-preference)`
- **Container queries** for component-level responsive layout
- **Fluid type** via `clamp(1rem, 2.5vw, 1.8rem)`
- **Scroll-triggered reveals** via IntersectionObserver
- **Focus rings** via `:focus-visible { outline: 2px solid accent; }`

## 7. `.replit` vs `replit.toml` split

| File | Purpose |
|---|---|
| `.replit` | Workflow definitions, nix modules/packages, port mappings, agent config |
| `replit.toml` | `[run]` command, `[env]` vars, `[deployment]` build/run, `[git]` ignore |

This is the pattern from SALES-BOT, weightlifting-equipment, WeddingOS, etc.

## 8. `replit.nix` (when you need system deps)

```nix
{ pkgs }: {
  deps = [
    pkgs.chromium    # for Playwright
    pkgs.libxcrypt   # for psycopg2
  ];
}
```

For Chromium, also run `python -m playwright install chromium --with-deps` in the build step.

---

**Reference repo:** https://github.com/BUTTERGANG/replit-starter-template
**AGENTS.md** has full architectural rationale for each decision.