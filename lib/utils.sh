#!/usr/bin/env bash

GREEN="\033[32m"
BLUE="\033[34m"
YELLOW="\033[33m"
RED="\033[31m"
NC="\033[0m"

info() { echo -e "${BLUE}[%]${NC} $*"; }
log() { echo -e "${GREEN}[✔]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
error() {
  echo -e "${RED}[x]${NC} $*" >&2
  exit 1
}

detect_os() {
  local os
  os="$(uname -s)"
  case "$os" in
  Darwin*) PLATFORM="macos" ;;
  Linux*) PLATFORM="linux" ;;
  *) error "Unsupported OS: $os" ;;
  esac
  export PLATFORM
  log "Detected OS: $PLATFORM"
}
