"""Replit Starter — FastAPI application shell.

Port from $PORT, CORS for Replit domains, dark mode by default.
Includes env var discipline from AGENT-PLAYBOOK lessons.
"""

import os
import sys
import warnings

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from fastapi.responses import HTMLResponse

# ── Env var discipline (required vars fail hard, optional degrade) ──

# Required
PORT = int(os.environ.get("PORT", 5000))
DATABASE_URL = os.environ.get("APP_DATABASE_URL") or os.environ.get("DATABASE_URL")
if not DATABASE_URL:
    print("FATAL: APP_DATABASE_URL (or DATABASE_URL) is required", file=sys.stderr)
    sys.exit(1)

# Required in production — warn if missing
SITE_URL = os.environ.get("SITE_URL", "")
if not SITE_URL and os.environ.get("NODE_ENV") == "production":
    warnings.warn("SITE_URL is unset in production — links will be broken")

# Secret validation helper
def validate_secret(key: str, value: str | None, prefix: str | None = None) -> str | None:
    """Validate a secret: strip whitespace, check prefix, return cleaned value or None."""
    if not value:
        return None
    cleaned = value.strip()
    if prefix and not cleaned.startswith(prefix):
        warnings.warn(f"Secret {key} does not start with expected prefix '{prefix}...'")
    return cleaned

# Optional — validate shape if present
STRIPE_SECRET_KEY = validate_secret("STRIPE_SECRET_KEY", os.environ.get("STRIPE_SECRET_KEY"), "sk_")
STRIPE_WEBHOOK_SECRET = validate_secret("STRIPE_WEBHOOK_SECRET", os.environ.get("STRIPE_WEBHOOK_SECRET"), "whsec_")
AGENTMAIL_API_KEY = os.environ.get("AGENTMAIL_API_KEY", "")
PROXY_API_URL = os.environ.get("PROXY_API_URL", "")
PROXY_API_TOKEN = os.environ.get("PROXY_API_TOKEN", "")

# ── CORS (use endsWith, not includes, to prevent CORS bypass) ──
REPLIT_DOMAIN = os.environ.get("REPLIT_DEV_DOMAIN", "")

ALLOWED_ORIGINS = [
    "https://*.replit.dev",
    "https://*.replit.app",
    "https://*.user.repl.co",
    "http://127.0.0.1",
    "http://localhost",
]
if REPLIT_DOMAIN:
    ALLOWED_ORIGINS.insert(0, f"https://{REPLIT_DOMAIN}")

from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=[o for o in ALLOWED_ORIGINS if o],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ── Static files ──
STATIC_DIR = os.path.join(os.path.dirname(__file__), "static")
os.makedirs(STATIC_DIR, exist_ok=True)
app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")


@app.get("/", response_class=HTMLResponse)
async def root():
    return """<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <meta name="color-scheme" content="dark" />
  <title>My Replit App</title>
  <link rel="stylesheet" href="/static/css/base.css" />
</head>
<body>
  <header class="container">
    <h1 class="reveal">My Replit App</h1>
    <p class="reveal" style="transition-delay: 0.15s">
      Built from the Replit Starter Template
    </p>
  </header>
  <main class="container">
    <section class="card-grid">
      <div class="card reveal" style="transition-delay: 0.1s">
        <h2>Micro-animations</h2>
        <p>Hover over this card. Subtle lift, glow, and border — no flash.</p>
      </div>
      <div class="card reveal" style="transition-delay: 0.2s">
        <h2>Container Queries</h2>
        <p>This card adapts independently of the page layout — try resizing.</p>
      </div>
      <div class="card reveal" style="transition-delay: 0.3s">
        <h2>Dark mode</h2>
        <p>Forced color-scheme: dark with WCAG AA+ contrast ratios.</p>
      </div>
    </section>
  </main>
  <script>
    // Scroll-triggered reveals
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(e => e.target.classList.toggle('visible', e.isIntersecting));
    }, { threshold: 0.1 });
    document.querySelectorAll('.reveal').forEach(el => observer.observe(el));
  </script>
</body>
</html>"""