#!/usr/bin/env bash
# Package names per package manager. Sourced by install.
#
# The same tool is named differently on each distro, which is exactly the sort
# of thing that makes "portable" dotfiles stop being portable. Keep the mapping
# here, in one place.

# Everything, for a machine you sit in front of.
PKGS_APT="git curl wget zsh tmux neovim fzf ripgrep fd-find bat eza zoxide jq tree htop direnv unzip build-essential"
PKGS_PACMAN="git curl wget zsh tmux neovim fzf ripgrep fd bat eza zoxide jq tree htop direnv unzip base-devel"
PKGS_DNF="git curl wget zsh tmux neovim fzf ripgrep fd-find bat eza zoxide jq tree htop direnv unzip @development-tools"
PKGS_APK="git curl wget zsh tmux neovim fzf ripgrep fd bat jq tree htop direnv unzip build-base"

# The subset worth installing on a server or in a container.
PKGS_MINIMAL_APT="git curl zsh tmux neovim fzf ripgrep fd-find bat jq"
PKGS_MINIMAL_PACMAN="git curl zsh tmux neovim fzf ripgrep fd bat jq"
PKGS_MINIMAL_DNF="git curl zsh tmux neovim fzf ripgrep fd-find bat jq"
PKGS_MINIMAL_APK="git curl zsh tmux neovim fzf ripgrep fd bat jq"

# Tools with no reliable distro package - installed from upstream instead.
# starship and zoxide both ship an official install script.
install_from_upstream() {
  if ! have starship; then
    info "installing starship from upstream"
    curl -sS https://starship.rs/install.sh | sh -s -- --yes >/dev/null 2>&1 \
      && ok "starship" || warn "starship install failed - prompt will fall back to plain zsh"
  fi
  if ! have delta && ! have git-delta; then
    skip "delta not available from this package manager; git will use its own pager"
  fi
}
