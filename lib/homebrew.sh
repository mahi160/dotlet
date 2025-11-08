#!/usr/bin/env bash

declare -ra apps=(
  "zsh"         # Modern shell with rich ecosystem
  "git"         # Version control system
  "stow"        # Symlink manager for dotfiles
  "fzf"         # Fuzzy finder for fast file/search navigation
  "eza"         # Modern 'ls' replacement with icons/colors
  "ripgrep"     # Fast recursive grep alternative
  "tree-sitter" # Parser generator for syntax highlighting
  "fastfetch"   # System info display (like neofetch)
  "tailscale"   # Zero-config VPN for secure networking

  "fnm" # Fast Node.js version manager

  "ghostty"    # Modern GPU-accelerated terminal emulator
  "starship"   # Fast, minimal shell prompt
  "neovim"     # Text editor (modern Vim)
  "tmux"       # Terminal multiplexer for session management
  "lazygit"    # TUI Git client
  "lazydocker" # TUI Docker client

  "raycast"   # Spotlight-style productivity launcher
  "rectangle" # Window management with shortcuts
  "alt-tab"   # macOS window switcher (like Windows-style Alt+Tab)
  "mos"       # Smooth scrolling utility for macOS
  "doll"      # Menubar notifications utility
  "caffeine"  # Keeps the display awake
  "localsend" # Send files between devices

  "brave"       # Main browser
  "qbittorrent" # Open-source torrent client
  "slack"       # Team communication app
  "whatsapp"    # Messaging app
  "shottr"      # Screenshot and annotation tool for macOS
  "affinity"    # Photo & Vector editor

  "zed" # Blazing fast code editor
  "zen" # Minimal browser or productivity app

  "font-jetbrains-mono-nerd-font" # The best font
)

install_apps() {
  local list_name="${1:-apps}"
  local -n apps="$list_name"

  info "Installing apps from homebrew..."
  if ! command -v brew &>/dev/null; then
    error "Homebrew not found"
  fi
  for app in "${apps[@]}"; do
    if brew list --formula "$app" &>/dev/null || brew list --cask "$app" &>/dev/null; then
      log "$app already installed, skipping..."
      continue
    fi

    if [[ "$type" == "cli" ]] || brew search --formula "^$app\$" | grep -q "^$app\$"; then
      info "Installing CLI tool: $app"
      brew install "$app"
    elif [[ "$type" == "cask" ]] || brew search --cask "^$app\$" | grep -q "^$app\$"; then
      info "Installing macOS app: $app"
      brew install --cask "$app"
    else
      warn "Warning: '$app' not found in brew repositories."
    fi
  done

  log "🎉 Finished installing apps from homebrew."
}
