# macOS packages. Applied by ./install via `brew bundle`.
#
# Note there is deliberately no `brew bundle cleanup` anywhere in this repo:
# it would uninstall anything not listed here, including things installed for
# work. Prune this list by hand instead.

# --- core CLI ---------------------------------------------------------------
brew "git"           # newer than the Xcode one
brew "gh"            # github cli
brew "neovim"
brew "tmux"
brew "fzf"           # fuzzy finder, used everywhere
brew "ripgrep"       # rg
brew "fd"            # find, but sane
brew "bat"           # cat with syntax highlighting
brew "eza"           # ls replacement
brew "zoxide"        # smarter cd
brew "jq"            # json
brew "yq"            # yaml
brew "delta"         # git diff pager
brew "lazygit"       # git tui
brew "direnv"        # per-directory env
brew "starship"      # prompt
brew "tree"
brew "wget"
brew "curl"
brew "htop"
brew "watch"

# --- zsh --------------------------------------------------------------------
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"

# --- gnu tools --------------------------------------------------------------
# Makes scripting behave the same here as on Linux and in CI. os/darwin.zsh
# puts these ahead of the BSD versions on PATH.
brew "coreutils"
brew "findutils"
brew "gnu-sed"
brew "gawk"
brew "grep"
brew "make"
brew "diffutils"
brew "moreutils"

# --- languages --------------------------------------------------------------
brew "go"
brew "uv"            # python packaging and environments
brew "python@3.13"
brew "node"          # nvm still manages per-project versions
brew "pnpm"
brew "tree-sitter-cli"

# --- work-specific (carried over from the previous Brewfile) -----------------
brew "kubernetes-cli"
brew "kubectx"
brew "aws-iam-authenticator"
brew "cloudflared"
brew "postgresql@18"
brew "protobuf"
brew "stripe-cli"
brew "cocoapods"
brew "openjdk"
brew "poppler"
brew "glow"          # markdown in the terminal

# --- casks ------------------------------------------------------------------
cask "wezterm"
cask "font-jetbrains-mono-nerd-font"
cask "temurin"
