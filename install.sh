#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$BASE_DIR/lib/utils.sh"
source "$BASE_DIR/lib/pkg.sh"
source "$BASE_DIR/lib/ssh.sh"
source "$BASE_DIR/lib/homebrew.sh"
source "$BASE_DIR/lib/install_dmg.sh"
source "$BASE_DIR/lib/env.sh"

show_help() {
  cat <<EOF
Usage: $(basename "$0") [command ...]

Dotlet Setup Script — run specific setup steps or everything by default.

Commands:
  all           Run full setup (default)
  os            Detect operating system
  pkg           Setup package manager (brew, apt, etc.)
  ssh           Setup SSH keys and Git configuration
  apps          Install base applications
  dmg           Install .dmg-based macOS apps (example: iina)
  env           Setup Node.js + pnpm environment
  help          Show this help message

Examples:
  $(basename "$0")             # Run full setup
  $(basename "$0") pkg ssh     # Run selected steps
  $(basename "$0") env         # Only setup Node environment
EOF
}

run_step() {
  case "$1" in
  os) detect_os ;;
  pkg) setup_package_manager ;;
  ssh) setup_ssh_and_git ;;
  apps) install_apps ;;
  dmg) install_dmg iina iina ;;
  env) setup_env ;;
  all) main ;;
  help) show_help ;;
  *)
    error "Unknown argument: $1"
    echo
    show_help
    exit 1
    ;;
  esac
}

main() {
  detect_os
  setup_package_manager
  setup_ssh_and_git
  install_apps
  install_dmg iina iina
  setup_env
  source ~/.zshrc
}

log "Starting dotlet setup..."

if [[ $# -eq 0 ]]; then
  log "No arguments provided — running full setup."
  main
else
  for arg in "$@"; do
    log "Running step: $arg"
    run_step "$arg"
  done
fi

log "✅ Dotlet setup completed successfully."
