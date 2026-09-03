# Replit Starter Template

Replit-specific companion to the AGENT-PLAYBOOK
(https://github.com/BUTTERGANG/AGENT-PLAYBOOK).

## AI agents: read this before coding

1. This repo covers Replit platform setup only. For the full build framework,
   lessons log, and architecture decisions, read AGENT-PLAYBOOK Phase 5 first.
2. All Replit apps must bind to `$PORT`, not a hardcoded value.
3. Claude Code + Hermes live in `workspace/.local/bin/` — PATH is set in
   both `replit.toml`'s `[env]` block AND `.config/bashrc`. Two layers.
4. CORS uses `endsWith` (not `includes`) to prevent domain-spoofing bypass.
5. Lockfile registry rewrite: `package-firewall.replit.local` → `registry.npmjs.org`
6. Replit's `[deployment]` env vars don't reach the build — set `SITE_URL`
   explicitly in `artifact.toml` or the deploy command.
7. Design DNA: dark mode, container queries, clamp() typography, micro-
   animations gated behind `prefers-reduced-motion: no-preference`,
   focus-visible outlines. Do not strip these defaults.
8. Cross-app proxy: `app/proxy.py` reads `PROXY_API_URL` + `PROXY_API_TOKEN`.