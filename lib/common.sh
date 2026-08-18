#!/usr/bin/env bash
# Shared helpers for install. Sourced, not executed.

# --- output -----------------------------------------------------------------
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  C_RESET=$'\033[0m'; C_BLUE=$'\033[34m'; C_GREEN=$'\033[32m'
  C_YELLOW=$'\033[33m'; C_RED=$'\033[31m'; C_DIM=$'\033[2m'
else
  C_RESET=""; C_BLUE=""; C_GREEN=""; C_YELLOW=""; C_RED=""; C_DIM=""
fi

step() { printf '\n%s==>%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
info() { printf '    %s\n' "$*"; }
skip() { printf '    %s· %s%s\n' "$C_DIM" "$*" "$C_RESET"; }
ok()   { printf '    %s✓%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '    %s!%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
die()  { printf '\n%serror:%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

# --- platform detection -----------------------------------------------------
detect_os() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux)
      if [ -n "${WSL_DISTRO_NAME:-}" ] || [ -e /proc/sys/fs/binfmt_misc/WSLInterop ]; then
        echo "wsl"
      else
        echo "linux"
      fi
      ;;
    *) echo "unknown" ;;
  esac
}

detect_pkgmgr() {
  for m in brew apt-get pacman dnf zypper apk; do
    have "$m" && { echo "$m"; return; }
  done
  echo "none"
}

# True when we can install system packages: either root, or sudo without a
# password prompt we can't answer in a non-interactive run.
can_sudo() {
  [ "$(id -u)" -eq 0 ] && return 0
  have sudo || return 1
  return 0
}

# --- file operations --------------------------------------------------------
# Move an existing real file out of the way before symlinking over it. Symlinks
# we created previously are simply replaced.
BACKUP_DIR=""
backup_path() {
  local target="$1"
  [ -e "$target" ] || [ -L "$target" ] || return 0
  # An existing symlink into this repo is already correct; leave it.
  if [ -L "$target" ]; then
    local dest; dest="$(readlink "$target")"
    case "$dest" in "$DOTFILES_DIR"*) return 0 ;; esac
  fi
  if [ -z "$BACKUP_DIR" ]; then
    BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR"
  fi
  local rel="${target#"$HOME"/}"
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  mv "$target" "$BACKUP_DIR/$rel"
  warn "moved existing $target -> $BACKUP_DIR/$rel"
}

# Symlink one path, backing up whatever was there.
link() {
  local src="$1" dst="$2"
  backup_path "$dst"
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
}
