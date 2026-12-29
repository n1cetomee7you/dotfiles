#!/usr/bin/env bash

set -Eeuo pipefail

REPO="https://github.com/n1cetomee7you/dotfiles.git"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
MISE_CONFIG="${DOTFILES_DIR}/config/mise/config.toml"
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage:
  ./install.sh [options]

Options:
  -h, --help       Show this help
  -n, --dry-run    Show planned actions without making changes

Environment:
  DOTFILES_DIR Installation directory (default: ~/.dotfiles)
EOF
}

log() {
  local level="$1"
  shift
  printf '[%s] [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S%z')" "$level" "$*" >&2
}

die() {
  log ERROR "$*"
  exit 1
}

on_error() {
  local status="$1"
  local command="$2"
  local line="$3"
  log ERROR "Command failed with status ${status} at line ${line}: ${command}"
  exit "$status"
}

trap 'on_error "$?" "$BASH_COMMAND" "${BASH_LINENO[0]}"' ERR

while (($# > 0)); do
  case "$1" in
  -h | --help)
    usage
    exit 0
    ;;
  -n | --dry-run)
    DRY_RUN=true
    ;;
  *)
    log ERROR "Unknown option: $1"
    usage >&2
    exit 1
    ;;
  esac
  shift
done

if "$DRY_RUN"; then
  log DRY-RUN "Starting installer preview; no changes will be made."
fi

log INFO "Checking dependencies"

if ! command -v git >/dev/null 2>&1; then
  if "$DRY_RUN"; then
    log DRY-RUN "Git is missing; a normal run would require Git before continuing."
  elif [[ "$(uname -s)" == "Darwin" ]]; then
    log WARN "Git is missing; requesting the macOS Command Line Tools."
    xcode-select --install || true
    die "Install the Command Line Tools, then rerun this script."
  else
    die "Git is required. Install Git, then rerun this script."
  fi
elif "$DRY_RUN"; then
  log DRY-RUN "Would check the Git version."
else
  git --version
fi

if ! command -v curl >/dev/null 2>&1; then
  if "$DRY_RUN"; then
    log DRY-RUN "curl is missing; a normal run would require curl to install mise."
  else
    die "curl is required to install mise."
  fi
fi

log INFO "Preparing dotfiles checkout at ${DOTFILES_DIR}"

if [[ -d "${DOTFILES_DIR}/.git" ]]; then
  log INFO "Using existing Git checkout at ${DOTFILES_DIR}"
elif [[ -e "${DOTFILES_DIR}" ]]; then
  die "${DOTFILES_DIR} exists but is not a Git repository."
elif "$DRY_RUN"; then
  log DRY-RUN "Would create $(dirname "${DOTFILES_DIR}") and clone ${REPO} into ${DOTFILES_DIR}."
else
  mkdir -p "$(dirname "${DOTFILES_DIR}")"
  log INFO "Cloning ${REPO}"
  git clone "${REPO}" "${DOTFILES_DIR}"
fi

log INFO "Initializing submodules"

if "$DRY_RUN"; then
  log DRY-RUN "Would initialize Git submodules in ${DOTFILES_DIR}."
else
  git -C "${DOTFILES_DIR}" submodule update --init --recursive
fi

log INFO "Checking mise"

export PATH="${HOME}/.local/bin:$PATH"

if ! command -v mise >/dev/null 2>&1; then
  if "$DRY_RUN"; then
    log DRY-RUN "Would install mise with: curl -fsSL https://mise.run | sh"
  else
    log INFO "Installing mise"
    curl -fsSL https://mise.run | sh
  fi
elif "$DRY_RUN"; then
  log DRY-RUN "Would report the installed mise version."
fi

if ! "$DRY_RUN"; then
  command -v mise >/dev/null 2>&1 || die "mise is not available on PATH."
  mise --version
fi

if [[ -d "${DOTFILES_DIR}/.git" ]]; then
  [[ -f "${MISE_CONFIG}" ]] || die "mise config not found: ${MISE_CONFIG}"
elif "$DRY_RUN"; then
  log DRY-RUN "Would check for ${MISE_CONFIG} after cloning the repository."
fi

log INFO "Bootstrapping machine"

if "$DRY_RUN"; then
  log DRY-RUN "Would run mise bootstrap --yes --skip-dirty with MISE_GLOBAL_CONFIG_FILE=${MISE_CONFIG}."
else
  env MISE_GLOBAL_CONFIG_FILE="${MISE_CONFIG}" \
    mise bootstrap --yes --skip-dirty
fi

log INFO "Applying dotfiles"

if "$DRY_RUN"; then
  log DRY-RUN "Would trust ${DOTFILES_DIR} and apply its dotfiles mapping."
else
  mise trust "${DOTFILES_DIR}"
  mise -C "${DOTFILES_DIR}" bootstrap dotfiles apply --yes
fi

if "$DRY_RUN"; then
  log DRY-RUN "Preview complete; no changes were made."
else
  log INFO "Dotfiles installation complete."
fi
