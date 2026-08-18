# ~/.zshenv - sourced by every zsh, interactive or not. Keep it tiny and fast.
#
# Its only real job is to point zsh at the real config directory so that $HOME
# stays clean. Everything else lives in $ZDOTDIR.

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# zsh only auto-sources $ZDOTDIR/.zshenv when ZDOTDIR was already set before
# this file ran, which it wasn't. So source it by hand.
[[ -f "$ZDOTDIR/.zshenv" ]] && source "$ZDOTDIR/.zshenv"
