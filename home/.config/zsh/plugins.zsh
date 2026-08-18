# Completion system and third-party plugins.
#
# There is deliberately no plugin manager here. Plugins are plain git clones
# that ./install puts in place, so shell startup never touches the network and
# there is no framework between you and your own config.

ZSH_PLUGIN_DIR="$XDG_DATA_HOME/zsh/plugins"

# Source a plugin by name, preferring a system package (brew/apt install it
# under share/) and falling back to our own clone.
_load_plugin() {
  local name="$1" f
  for f in \
    "$ZSH_PLUGIN_DIR/$name/$name.zsh" \
    "$ZSH_PLUGIN_DIR/$name/$name.plugin.zsh" \
    "${HOMEBREW_PREFIX:-/opt/homebrew}/share/$name/$name.zsh" \
    "/usr/share/zsh/plugins/$name/$name.zsh" \
    "/usr/share/$name/$name.zsh"
  do
    [[ -r "$f" ]] && { source "$f"; return 0; }
  done
  return 1
}

# --- completion -------------------------------------------------------------
# Brew ships extra completion definitions; they must be on fpath before compinit.
[[ -n "$HOMEBREW_PREFIX" ]] && fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
fpath=("$ZDOTDIR/completions" $fpath)

autoload -Uz compinit
_zcompdump="$XDG_CACHE_HOME/zsh/zcompdump"
mkdir -p "${_zcompdump:h}"
# Rebuild the completion cache at most once a day; otherwise trust it (-C),
# which saves ~100ms on every single shell you open.
if [[ -n "$_zcompdump"(#qN.mh+24) ]]; then
  compinit -d "$_zcompdump"
  touch "$_zcompdump"
else
  compinit -C -d "$_zcompdump"
fi
unset _zcompdump

zstyle ':completion:*' menu select                        # arrow-key menu
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"   # colourise it
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"
zstyle ':completion:*' special-dirs true                  # complete ./ and ../
# Case-insensitive, then partial-word, then substring matching - in that order,
# so exact matches always win before it starts guessing.
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*:*:kill:*:processes' command 'ps -u $USER -o pid,%cpu,cmd'

# --- plugins ----------------------------------------------------------------
_load_plugin zsh-autosuggestions
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_MANUAL_REBIND=1     # measurably faster on long lines

# Must be sourced after everything else that binds widgets.
_load_plugin zsh-syntax-highlighting
