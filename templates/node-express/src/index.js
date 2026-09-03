const express = require('express');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 5000;
const REPLIT_DOMAIN = process.env.REPLIT_DEV_DOMAIN || '';

// ── CORS for Replit preview/deploy domains ──
app.use(cors({
  origin: [
    REPLIT_DOMAIN && `https://${REPLIT_DOMAIN}`,
    /\.replit\.dev$/,
    /\.replit\.app$/,
    /\.user\.repl\.co$/,
    'http://127.0.0.1',
    'http://localhost',
  ].filter(Boolean),
}));

app.use(express.json());

app.get('/', (req, res) => {
  res.send(`<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <meta name="color-scheme" content="dark" />
  <title>My Replit App</title>
  <style>${getBaseCSS()}</style>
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
        <p>Hover over this card. Subtle lift, glow, and border.</p>
      </div>
      <div class="card reveal" style="transition-delay: 0.2s">
        <h2>Container Queries</h2>
        <p>This card adapts independently — try resizing.</p>
      </div>
      <div class="card reveal" style="transition-delay: 0.3s">
        <h2>Dark mode</h2>
        <p>Forced color-scheme: dark with WCAG AA+ contrast</p>
      </div>
    </section>
  </main>
  <script>
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(e => e.target.classList.toggle('visible', e.isIntersecting));
    }, { threshold: 0.1 });
    document.querySelectorAll('.reveal').forEach(el => observer.observe(el));
  </script>
</body>
</html>`);
});

function getBaseCSS() {
  return `
:root {
  color-scheme: dark;
  --bg-primary: #0f1117; --bg-card: #1e2130; --bg-secondary: #1a1d27;
  --text-primary: #e4e6f0; --text-secondary: #9498a8;
  --accent: #6c72ff; --accent-glow: rgba(108,114,255,0.3);
  --border: #2a2d3a; --radius: 12px;
}
* { box-sizing: border-box; margin: 0; padding: 0; }
body {
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
  background: var(--bg-primary); color: var(--text-primary);
  line-height: 1.6; min-height: 100dvh;
}
h1 { font-size: clamp(1.8rem, 4vw, 3rem); }
h2 { font-size: clamp(1.3rem, 2.5vw, 1.8rem); }
.container { width: min(100% - 2rem, 1200px); margin-inline: auto; padding-block: clamp(2rem, 5vh, 4rem); }
.card-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 280px), 1fr)); gap: 1.5rem; margin-block: 2rem; }
.card { background: var(--bg-card); border: 1px solid var(--border); border-radius: var(--radius); padding: 1.5rem; container-type: inline-size; transition: transform 0.25s, box-shadow 0.25s, border-color 0.25s; }
@media (prefers-reduced-motion: no-preference) {
  .card:hover { transform: translateY(-3px); box-shadow: 0 8px 30px rgba(0,0,0,0.3); border-color: var(--accent); }
}
.reveal { opacity: 0; transform: translateY(20px); transition: opacity 0.5s, transform 0.5s; }
.reveal.visible { opacity: 1; transform: translateY(0); }
a { color: var(--accent); text-decoration: none; border-bottom: 1px solid transparent; transition: border-color 0.2s; }
a:hover { border-bottom-color: var(--accent); }
:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
::-webkit-scrollbar { width: 8px; }
::-webkit-scrollbar-thumb { background: var(--border); border-radius: 4px; }
`;
}

app.listen(PORT, '0.0.0.0', () => {
  console.log(`listening on http://0.0.0.0:${PORT}`);
});