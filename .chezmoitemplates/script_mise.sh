# shellcheck shell=bash

mise_prerequisites() {
  if ! command -v mise > /dev/null; then
    log_error "Mise | Mise binary is not in path, cannot proceed!"
    exit 1
  fi
}

# Copies mise.lock from the source tree into the given directory, together with the dependency sidecars it
# points at. mise.lock records each sidecar (e.g. a pipx tool's uv.lock) by a path relative to itself, and in
# the source tree mise writes them under .mise/locks/. chezmoi skips source entries that start with a dot, so
# they reach a machine only by being copied with the lock. Without them, installing a tool that has one fails
# with "dependency sidecar ...: No such file or directory". The sidecar directory is replaced wholesale, so
# sidecars of tools no longer locked do not linger.
copy_mise_lock() {
  local source_dir="{{ .chezmoi.sourceDir }}/private_dot_config/mise"
  local dest_dir="${1}"
  cp "${source_dir}/mise.lock" "${dest_dir}/mise.lock"
  rm -rf "${dest_dir}/.mise/locks"
  if [[ -d "${source_dir}/.mise/locks" ]]; then
    mkdir -p "${dest_dir}/.mise"
    cp -R "${source_dir}/.mise/locks" "${dest_dir}/.mise/locks"
  fi
}

show_mise_env() {
  log_info "Mise | Using mise env..."
  env | grep '^MISE' | sort | sed -E 's|^(.*)|    \1|g'
}

display_installed_mise_packages() {
  log_info "Mise | Displaying installed packages..."
  if mise ls 2>&1 | sed -E 's|^(.*)|    \1|g'; then
    log_success "Mise | Installed packages displayed."
  else
    log_warning "Mise | Could not display installed packages, continuing."
  fi
}

install_mise_packages() {
  log_info "Mise | Installing mise packages..."
  mise install 2>&1 | sed -E 's|^(.*)|    \1|g'
  log_success "Mise | Mise install is complete."
}

upgrade_mise_packages() {
  log_info "Mise | Activating Mise..."
  eval "$(mise activate bash)" 2>&1 | sed -E 's|^(.*)|    \1|g'

  log_info "Mise | Installing or upgrading mise packages..."
  mise upgrade --yes 2>&1 | sed -E 's|^(.*)|    \1|g'
  log_success "Mise | Mise upgrade is complete."
}
