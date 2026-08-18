# Environment for every shell, including non-interactive ones (scripts, ssh
# commands, editors shelling out). Nothing here may print output or be slow.

export DOTFILES="${DOTFILES:-$HOME/projects/dotfiles}"

# Editor. nvim if present, else vim, else vi - so this file is safe on a box
# where nvim was never installed.
if command -v nvim >/dev/null 2>&1; then
  export EDITOR=nvim
elif command -v vim >/dev/null 2>&1; then
  export EDITOR=vim
else
  export EDITOR=vi
fi
export VISUAL="$EDITOR"
export PAGER=less
export LESS='-R -F -X'

# Language toolchains
export GOPATH="$HOME/go"
export PNPM_HOME="$HOME/Library/pnpm"
export NVM_DIR="$HOME/.nvm"
export CARGO_HOME="$XDG_DATA_HOME/cargo"

# gpg needs to know which terminal to prompt on
export GPG_TTY="${TTY:-$(tty 2>/dev/null)}"

# Keep dotfile litter out of $HOME where the tool supports it
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export AWS_CONFIG_FILE="$XDG_CONFIG_HOME/aws/config"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"

# --- PATH -------------------------------------------------------------------
# path is zsh's array view of PATH. -U keeps it deduplicated automatically,
# so re-sourcing this file can never grow PATH without bound.
typeset -U path PATH

path=(
  "$HOME/bin"
  "$HOME/.local/bin"
  "$DOTFILES/bin"
  "$GOPATH/bin"
  "$PNPM_HOME"
  "$CARGO_HOME/bin"
  "$HOME/.pub-cache/bin"   # dart / flutter globals
  "$HOME/fvm/bin"          # flutter version manager
  $path
)

# Homebrew, wherever it landed: Apple Silicon, Intel, or Linuxbrew.
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x "$_brew" ]]; then
    eval "$("$_brew" shellenv)"
    break
  fi
done
unset _brew

# Drop entries that don't exist on this machine, so PATH stays honest.
path=(${^path}(N-/))
export PATH
