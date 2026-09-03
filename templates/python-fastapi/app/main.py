"""Replit Starter — FastAPI application shell.

Port from $PORT, CORS for Replit domains, dark mode by default.
"""

import os

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from fastapi.responses import HTMLResponse

app = FastAPI(title="My Replit App", version="0.1.0")

# ── Read port from environment ──
PORT = int(os.environ.get("PORT", 5000))
REPLIT_DOMAIN = os.environ.get("REPLIT_DEV_DOMAIN", "")

# ── Allow Replit preview and deploy domains ──
ALLOWED_ORIGINS = [
    f"https://{REPLIT_DOMAIN}" if REPLIT_DOMAIN else "",
    "https://*.replit.dev",
    "https://*.replit.app",
    "https://*.user.repl.co",
    "http://127.0.0.1",
    "http://localhost",
]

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