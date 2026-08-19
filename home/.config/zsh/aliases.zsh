# Aliases. Anything that needs arguments or logic belongs in functions.zsh.

# --- listing ----------------------------------------------------------------
# eza if present, otherwise fall back to ls with whichever colour flag this
# platform's ls understands (GNU wants --color, BSD wants -G).
if command -v eza >/dev/null; then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -l  --group-directories-first --icons=auto --git --time-style=relative'
  alias la='eza -la --group-directories-first --icons=auto --git --time-style=relative'
  alias lt='eza --tree --level=2 --group-directories-first --icons=auto'
elif ls --color=auto >/dev/null 2>&1; then
  alias ls='ls --color=auto --group-directories-first -F'
  alias ll='ls --color=auto -alhF --group-directories-first'
  alias la='ls --color=auto -AlhF'
else
  alias ls='ls -GF'
  alias ll='ls -GalhF'
  alias la='ls -GAlhF'
fi

# --- navigation -------------------------------------------------------------
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'

# --- core tools -------------------------------------------------------------
alias grep='grep --color=auto'
alias mkdir='mkdir -p'
alias df='df -h'
alias du='du -h'
alias tailf='tail -f'

command -v bat  >/dev/null && alias cat='bat --paging=never --style=plain'
command -v btop >/dev/null && alias top='btop'
command -v rg   >/dev/null || alias rg='grep -rn'   # so muscle memory still works

# --- git --------------------------------------------------------------------
# Short forms only for what you run dozens of times a day. Everything else is
# a git alias in ~/.config/git/config, so it works outside zsh too.
alias g='git'
alias gs='git status --short --branch'
alias gd='git diff'
alias gds='git diff --staged'
alias ga='git add'
alias gc='git commit'
alias gca='git commit --amend'
alias gp='git push'
alias gl='git pull --ff-only'
alias gco='git checkout'
alias gsw='git switch'
alias gb='git branch -v'
alias glog='git log --graph --oneline --decorate -20'
alias gwip='git wip'
command -v lazygit >/dev/null && alias lg='lazygit'

# --- editor -----------------------------------------------------------------
alias v='$EDITOR'
alias vi='$EDITOR'
alias vim='$EDITOR'
alias zc='$EDITOR $ZDOTDIR/.zshrc'
alias vc='$EDITOR $XDG_CONFIG_HOME/nvim'
alias dot='cd $DOTFILES'

# --- tmux -------------------------------------------------------------------
alias t='tmux'
alias ta='tmux attach'
alias tl='tmux list-sessions'
alias tn='tmux new -s'
# One long-lived catch-all session: attach if it exists, create it if not.
alias tw='tmux new-session -A -s work'

# --- language toolchains ----------------------------------------------------
alias gt='go test ./...'
alias gtv='go test ./... -v'
alias gr='go run .'
alias pn='pnpm'
alias pnx='pnpm dlx'
alias py='python3'

# --- agents -----------------------------------------------------------------
# Deliberately no --dangerously-skip-permissions alias. If you want to run
# without prompts, do it consciously per session rather than binding it to two
# keystrokes you'll press by reflex.
alias cl='claude'
alias clc='claude --continue'
alias clr='claude --resume'
# Auto mode still asks about anything destructive or outward-facing; it is not
# the same as bypassing permission checks.
alias cca='claude --permission-mode auto'
