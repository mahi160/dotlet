#!/usr/bin/env bash

setup_env() {
  info "Setting up Node environment..."

  fnm install 24 || {
    error "Failed to install Node.js."
  }
  fnm use 24

  npm install -g pnpm || {
    error "Failed to install pnpm."
    return 1
  }
  pnpm setup

  local node_v
  node_v=$(node -v)
  local pnpm_v
  pnpm_v=$(pnpm -v)

  log "Installed Node.js ($node_v) with pnpm ($pnpm_v)."
}
