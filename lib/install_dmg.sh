#!/usr/bin/env bash
set -euo pipefail

install_dmg() {
  local owner="$1"        # e.g. iina
  local repo="$2"         # e.g. iina
  local app_name="${3:-}" # optional, auto-detect if not given
  local tmp_dmg="/tmp/${repo}.dmg"

  info "Fetching latest release for ${owner}/${repo} ..."
  local dmg_url
  dmg_url=$(curl -s "https://api.github.com/repos/${owner}/${repo}/releases/latest" |
    grep "browser_download_url" | grep "\.dmg\"" | head -n1 | awk -F\" '{print $4}')

  if [[ -z "$dmg_url" ]]; then
    error "Error: Could not find .dmg in latest release." >&2
  fi

  info "Downloading $dmg_url ..."
  curl -L -o "$tmp_dmg" "$dmg_url"

  info "Mounting DMG ..."
  local mount_point
  mount_point=$(hdiutil attach "$tmp_dmg" -nobrowse | awk -F $'\t' '/\/Volumes\//{print $3; exit}')

  if [[ -z "$mount_point" ]]; then
    error "Error: Failed to mount DMG." >&2
  fi
  echo "Mounted at: $mount_point"

  # Find .app if not provided
  if [[ -z "$app_name" ]]; then
    app_name=$(find "$mount_point" -maxdepth 2 -name "*.app" -exec basename {} \; | head -n1)
  fi

  if [[ -z "$app_name" ]]; then
    error "Error: No .app found in DMG." >&2
    hdiutil detach "$mount_point" >/dev/null 2>&1 || true
  fi

  info "Installing ${app_name} to /Applications ..."
  sudo rm -rf "/Applications/${app_name}" >/dev/null 2>&1 || true
  sudo cp -R "$mount_point/${app_name}" /Applications/
  sudo xattr -rd com.apple.quarantine "/Applications/${app_name}" 2>/dev/null || true
  log "Installed ${app_name}"

  info "Unmounting DMG ..."
  hdiutil detach "$mount_point" >/dev/null 2>&1 || true
  rm -f "$tmp_dmg"

  info "🎉 Done installing ${app_name}!"
}
