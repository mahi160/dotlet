#!/usr/bin/env bash

setup_ssh() {
  local ssh_dir="$HOME/.ssh"
  local ssh_config="$ssh_dir/config"

  mkdir -p "$ssh_dir"

  info "Setting up SSH..."

  read -rp "Enter SSH key name (press Enter to use the default personal key): " key_name
  key_name="${key_name:-id_ed25519}"
  local key_path="$ssh_dir/$key_name"

  # Overwrite check
  if [[ -f "${key_path}" || -f "${key_path}.pub" ]]; then
    warn "Key '${key_name}' already exists"
    read -rp "Do you want to overwrite it? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
      log "Skipped key generation for '${key_name}'."
      return 0
    fi
    rm -f "${key_path}" "${key_path}.pub"
    log "Old key '${key_name}' removed."
  fi

  # Prompt for metadata
  read -rp "Enter your Git username: " user
  read -rp "Enter your email: " email

  # Generate new SSH key
  ssh-keygen -t ed25519 -C "$email" -f "$key_path" -N "" -q
  log "SSH key '${key_name}' generated."

  # SSH CONFIG
  if [[ ! -f "$ssh_config" ]]; then
    info "Creating new SSH config at $ssh_config"
    cat >"$ssh_config" <<EOF
# SSH Configuration
Host *
    AddKeysToAgent yes
    UseKeychain yes
    IdentitiesOnly yes
EOF
    log "Base SSH config created."
  fi

  local host_name
  if [[ "$key_name" == "id_ed25519" ]]; then
    host_name="github.com"
  else
    host_name="${key_name}.github.com"
  fi

  if ! grep -q "Host ${host_name}" "$ssh_config"; then
    cat >>"$ssh_config" <<EOF

Host ${host_name}
    HostName github.com
    User git
    IdentityFile ${key_path}
EOF
    log "Added SSH host '${host_name}' to config."
  else
    log "SSH config already contains '${host_name}', skipped."
  fi

  echo
  log "Public key (${key_name}.pub):"
  echo "----------------------------------------"
  cat "${key_path}.pub"
  echo "----------------------------------------"

  # Git config
  # setup_git "$key_name" "$user" "$email"
}

setup_git() {
  local key_name="$1"
  local user="$2"
  local email="$3"
  local git_config="$HOME/.gitconfig"

  info "Configuring Git user profiles..."
  touch "$git_config"

  if [[ "$key_name" == "id_ed25519" ]]; then
    if ! grep -q "^\[user\]" "$git_config"; then
      cat >>"$git_config" <<EOF

[user]
    name = ${user}
    email = ${email}
EOF
      log "Added default Git profile."
    else
      log "Default Git profile already exists, skipped."
    fi
  else
    if ! grep -q "\[user \"${key_name}\"\]" "$git_config"; then
      cat >>"$git_config" <<EOF

[user ${key_name}]
    name = ${user}
    email = ${email}
EOF
      log "Added Git profile for '${key_name}'."
    else
      log "Git config already contains user '${key_name}', skipped."
    fi
  fi
  ask_again
}

ask_again() {
  read -rp "Would you like to set up another SSH key? (y/N): " again
  if [[ "$again" =~ ^[Yy]$ ]]; then
    setup_ssh
  else
    log "SSH setup complete."
  fi
}
