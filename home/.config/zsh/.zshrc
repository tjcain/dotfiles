# Interactive shell config. Sourced only for shells you actually type into.
#
# Layout:
#   .zshenv       env + PATH, every shell (see also ~/.zshenv)
#   .zshrc        this file - wiring only, the parts live in the modules below
#   options.zsh   shell behaviour, history
#   plugins.zsh   completion + third-party plugins
#   aliases.zsh   aliases
#   functions.zsh functions
#   keybindings.zsh
#   os/*.zsh      per-platform overlay, exactly one is loaded
#   local.zsh     machine-specific, never committed

# Profiling: start a shell with ZPROF=1 to find what's slow.
[[ -n "$ZPROF" ]] && zmodload zsh/zprof

_zsh_source() { [[ -r "$1" ]] && source "$1"; }

# --- re-assert PATH order ---------------------------------------------------
# macOS runs path_helper from /etc/zprofile, which happens AFTER .zshenv and
# rebuilds PATH with the system directories first. The effect is that
# /usr/bin/git (Apple's, older) shadows the Homebrew git we actually installed.
# Re-prepend here, at .zshrc time, once path_helper has finished. `typeset -U
# path` from .zshenv means re-adding an entry moves it to the front instead of
# duplicating it. This runs before the per-OS overlay so that overlay's own
# additions (GNU coreutils) still end up ahead of these.
[[ -n "$HOMEBREW_PREFIX" ]] && path=("$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin" $path)
path=("$HOME/bin" "$HOME/.local/bin" "$DOTFILES/bin" "$GOPATH/bin" $path)
path=(${^path}(N-/))
export PATH

_zsh_source "$ZDOTDIR/options.zsh"
_zsh_source "$ZDOTDIR/plugins.zsh"
_zsh_source "$ZDOTDIR/aliases.zsh"
_zsh_source "$ZDOTDIR/functions.zsh"
_zsh_source "$ZDOTDIR/keybindings.zsh"

# Per-platform overlay. Only one of these ever matches.
case "$OSTYPE" in
  darwin*) _zsh_source "$ZDOTDIR/os/darwin.zsh" ;;
  linux*)
    _zsh_source "$ZDOTDIR/os/linux.zsh"
    # WSL identifies as linux but needs extra handling on top.
    [[ -n "$WSL_DISTRO_NAME" || -r /proc/sys/fs/binfmt_misc/WSLInterop ]] \
      && _zsh_source "$ZDOTDIR/os/wsl.zsh"
    ;;
esac

# --- tool integrations ------------------------------------------------------
# Each is guarded, so a machine missing the tool just skips it silently.

command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
command -v direnv   >/dev/null && eval "$(direnv hook zsh)"
command -v fzf      >/dev/null && source <(fzf --zsh) 2>/dev/null

# nvm is slow to load, so only pay for it when node work actually starts.
# Calling nvm, node, npm, npx or pnpm loads the real thing and re-runs it.
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  _load_nvm() {
    unfunction nvm node npm npx pnpm 2>/dev/null
    source "$NVM_DIR/nvm.sh"
    [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
  }
  for _cmd in nvm node npm npx pnpm; do
    eval "${_cmd}() { _load_nvm; ${_cmd} \"\$@\"; }"
  done
  unset _cmd
fi

# Machine-specific overrides and anything secret. Gitignored by design.
_zsh_source "$ZDOTDIR/local.zsh"

unfunction _zsh_source
[[ -n "$ZPROF" ]] && zprof
