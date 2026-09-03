#!/usr/bin/env bash
# ────────────────────────────────────────────
# Replit Boot — runs every container wake
# Installs Claude Code + Hermes in persisted paths
# Sets up .config/bashrc for shell env persistence
# ────────────────────────────────────────────

set -euo pipefail

WORKSPACE="${REPL_HOME:-/home/runner}/workspace"
LOCAL_BIN="${WORKSPACE}/.local/bin"
LOCAL_STATE="${WORKSPACE}/.local/state"
CONFIG_DIR="${WORKSPACE}/.config"
BOOT_LOG="${WORKSPACE}/.replit-boot.log"

mkdir -p "$LOCAL_BIN" "$LOCAL_STATE/claude" "$LOCAL_STATE/hermes" "$CONFIG_DIR"

log() { echo "[boot] $(date '+%H:%M:%S') $*" | tee -a "$BOOT_LOG"; }

# ── Layer 1: Claude Code (persisted version) ──
ensure_claude() {
  local claude_bin="${LOCAL_BIN}/claude"

  if [ -f "$claude_bin" ] && "$claude_bin" --version &>/dev/null; then
    log "claude already installed ($("$claude_bin" --version 2>/dev/null))"
    return
  fi

  log "installing claude code..."
  mkdir -p /tmp/claude-install
  curl -sL https://claude.ai/install.sh -o /tmp/claude-install/install.sh
  chmod +x /tmp/claude-install/install.sh

  # Install into persisted path
  CLAUDE_CONFIG_DIR="${LOCAL_STATE}/claude" \
    /tmp/claude-install/install.sh 2>&1 | tee -a "$BOOT_LOG"

  # Ensure the symlink points to persisted path
  if [ -f "$claude_bin" ]; then
    log "claude installed at $claude_bin"
  else
    # Find where it landed and symlink
    local latest_ver
    latest_ver=$(ls -t "${LOCAL_STATE}/claude/versions/" 2>/dev/null | head -1)
    if [ -n "$latest_ver" ]; then
      ln -sf "${LOCAL_STATE}/claude/versions/$latest_ver/claude" "$claude_bin"
      log "claude symlinked from version $latest_ver"
    else
      log "WARNING: claude install finished but binary not found — check $BOOT_LOG"
    fi
  fi
  rm -rf /tmp/claude-install
}

# ── Layer 2: Hermes ──
ensure_hermes() {
  local hermes_bin="${LOCAL_BIN}/hermes"

  if [ -f "$hermes_bin" ] && "$hermes_bin" --version &>/dev/null; then
    log "hermes already installed ($("$hermes_bin" --version 2>/dev/null | head -1))"
    return
  fi

  log "installing hermes agent..."
  curl -fsSL https://hermes-agent.sh/install.sh | bash 2>&1 | tee -a "$BOOT_LOG"

  # Move to persisted path if installed elsewhere
  if command -v hermes &>/dev/null; then
    cp "$(command -v hermes)" "$hermes_bin" 2>/dev/null || true
  fi

  if [ -f "$hermes_bin" ]; then
    log "hermes installed at $hermes_bin"
  else
    log "WARNING: hermes install may have failed — check $BOOT_LOG"
  fi
}

# ── Layer 3: .config/bashrc for interactive shells ──
ensure_bashrc() {
  local bashrc="${CONFIG_DIR}/bashrc"

  # Nix's replit-bashrc sources this for interactive shells when REPLIT_MODE is unset
  if [ ! -f "$bashrc" ] || ! grep -q "CLAUDE_CONFIG_DIR" "$bashrc" 2>/dev/null; then
    cat > "$bashrc" <<'BASHRC'
# ── Replicated from replit.toml [env] block ──
# This file is sourced by Nix's replit-bashrc for interactive shells.
# It's the fallback when the .replit env rebuild pipeline doesn't fire.

export CLAUDE_CONFIG_DIR="${HOME}/workspace/.local/state/claude"
export HERMES_CONFIG_DIR="${HOME}/workspace/.local/state/hermes"
export PATH="${HOME}/workspace/.local/bin:${HOME}/workspace/node_modules/.bin:${PATH}"

# Convenience aliases
alias claude-resume='claude'
alias cr='claude'
alias hermes-resume='hermes'
BASHRC
    log ".config/bashrc written"
  else
    log ".config/bashrc already present"
  fi
}

# ── Run ──
log "=== boot.sh starting ==="
ensure_claude
ensure_hermes
ensure_bashrc
log "=== boot.sh done ==="