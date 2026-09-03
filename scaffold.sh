#!/usr/bin/env bash
# ────────────────────────────────────────────
# Replit Starter Template — Scaffold CLI
# Usage: bash scaffold.sh <project-name> [variant]
#
# Variants: python-fastapi (default), node-express, node-nextjs
#
# Copies the template into a new directory, renames placeholders,
# and prints setup instructions.
# ────────────────────────────────────────────

set -euo pipefail

# ── Config ──
TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/templates"
PROJECT_NAME="${1:-}"
VARIANT="${2:-python-fastapi}"
TARGET_DIR=""

# ── Colors ──
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

usage() {
  cat <<USAGE
${BLUE}Replit Starter Template — Scaffold${NC}

Usage:  bash scaffold.sh <project-name> [variant]

Variants:
  python-fastapi   (default) FastAPI + httpx + psycopg2
  node-express     Express.js + CORS
  node-nextjs      Next.js (App Router)

Examples:
  bash scaffold.sh my-app
  bash scaffold.sh earls-scraper node-express
  bash scaffold.sh thrift-lens-v2 node-nextjs
USAGE
  exit 1
}

# ── Validate ──
if [ -z "$PROJECT_NAME" ]; then
  usage
fi

TEMPLATE_PATH="${TEMPLATE_DIR}/${VARIANT}"

if [ ! -d "$TEMPLATE_PATH" ]; then
  echo -e "${YELLOW}Error: variant '$VARIANT' not found${NC}"
  echo "Available variants:"
  for d in "$TEMPLATE_DIR"/*/; do
    echo "  - $(basename "$d")"
  done
  exit 1
fi

TARGET_DIR="$(pwd)/${PROJECT_NAME}"

if [ -d "$TARGET_DIR" ]; then
  echo -e "${YELLOW}Warning: '$TARGET_DIR' already exists${NC}"
  read -rp "Overwrite? (y/N) " confirm
  if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "Aborted."
    exit 1
  fi
fi

# ── Copy template ──
echo -e "${BLUE}Scaffolding ${PROJECT_NAME} (${VARIANT})...${NC}"

rsync -a --delete "$TEMPLATE_PATH/" "$TARGET_DIR/"

# ── Copy shared scripts ──
SCRIPT_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/scripts"
mkdir -p "$TARGET_DIR/scripts"
cp -r "$SCRIPT_SRC/"* "$TARGET_DIR/scripts/"
chmod +x "$TARGET_DIR/scripts/"*.sh

# ── Copy .config/bashrc ──
CONFIG_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/.config"
mkdir -p "$TARGET_DIR/.config"
cp -r "$CONFIG_SRC/"* "$TARGET_DIR/.config/"

# ── Rename placeholders ──
rename_placeholder() {
  local pattern="$1"
  local replacement="$2"
  local dir="${3:-$TARGET_DIR}"

  # Rename files/dirs containing placeholder
  find "$dir" -depth -name "*${pattern}*" | while read -r item; do
    local new_name
    new_name="$(dirname "$item")/$(basename "$item" | sed "s/${pattern}/${replacement}/g")"
    if [ "$item" != "$new_name" ]; then
      mv "$item" "$new_name" 2>/dev/null || true
    fi
  done

  # Replace in file contents
  grep -rl "$pattern" "$dir" --include="*.py" --include="*.js" --include="*.json" \
    --include="*.toml" --include="*.md" --include="*.html" --include="*.css" \
    --include="*.yaml" --include="*.yml" 2>/dev/null | while read -r file; do
    sed -i "s/${pattern}/${replacement}/g" "$file"
  done
}

rename_placeholder "my-replit-app" "$PROJECT_NAME"
rename_placeholder "My Replit App" "$(echo "$PROJECT_NAME" | sed 's/-/ /g; s/\b\(.\)/\u\1/g')"

# ── Make executable ──
find "$TARGET_DIR" -name "*.sh" -exec chmod +x {} \;

echo ""
echo -e "${GREEN}✓ Scaffolded ${PROJECT_NAME} at:${NC}"
echo "  $TARGET_DIR"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo ""
echo "  1. cd ${PROJECT_NAME}"
echo "  2. bash scripts/boot.sh         # Install Claude Code + Hermes"
echo "  3. Set Replit Secrets:           # In Replit GUI"
echo "     - DATABASE_URL (Neon conn string)"
echo "     - PROXY_API_URL + PROXY_API_TOKEN (optional)"
echo "  4. bash scripts/setup-db.sh      # Test DB connection"
echo "  5. Import to Replit:"
echo "     replit.com → Create → Import from GitHub"
echo ""
echo -e "${YELLOW}Template-specific README + quickstart at:${NC}"
echo "  $TARGET_DIR/README.md"