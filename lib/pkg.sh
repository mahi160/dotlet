#!/usr/bin/env bash

setup_package_manager() {
  if [[ "$PLATFORM" == "macos" ]]; then
    if ! command -v brew &>/dev/null; then
      warn "Homebrew not found. Installing..."
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      log "Homebrew installed."
    else
      log "Homebrew already installed."
    fi

  elif [[ "$PLATFORM" == "linux" ]]; then
    if command -v yay &>/dev/null; then
      log "Yay found."
    elif command -v pacman &>/dev/null; then
      warn "Installing yay (Arch-based)..."
      sudo pacman -Sy --needed --noconfirm git base-devel
      git clone https://aur.archlinux.org/yay.git /tmp/yay
      (cd /tmp/yay && makepkg -si --noconfirm)
      log "Yay installed."
    else
      error "No supported package manager found."
    fi
  fi
}
