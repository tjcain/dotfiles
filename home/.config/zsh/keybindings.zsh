# Emacs-style line editing. Vi mode is available (bindkey -v) but emacs mode
# keeps ctrl-a/ctrl-e/ctrl-r muscle memory working the same in every shell you
# ssh into, which matters more than modal editing on a command line.
bindkey -e

# Accept the greyed-out autosuggestion. ctrl-f is easier to reach than the
# right arrow and doesn't require leaving the home row.
bindkey '^f' autosuggest-accept

# History search that respects what you have already typed: type `git ` then
# press up, and you only walk through git commands.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search      # up arrow
bindkey '^[[B' down-line-or-beginning-search    # down arrow
bindkey '^p'   up-line-or-beginning-search
bindkey '^n'   down-line-or-beginning-search

# Word-wise movement with alt-arrow, and sane delete keys.
bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word
bindkey '^[[3~'   delete-char
bindkey '^u'      backward-kill-line   # bash-like: kill to start, not whole line

# ctrl-x ctrl-e opens the current command line in $EDITOR. Invaluable for
# untangling a long pipeline.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^x^e' edit-command-line

# ctrl-z again to foreground the job you just suspended.
_resume_job() { [[ $#BUFFER -eq 0 ]] && { fg 2>/dev/null; zle redisplay } || zle push-input }
zle -N _resume_job
bindkey '^z' _resume_job

# alt-f (M-f): fuzzy-pick a project and jump to its tmux session.
# ctrl-f is already taken by autosuggest-accept, hence alt.
# This does shadow emacs-mode's alt-f = forward-word; alt-RightArrow, bound
# above, still does forward-word if you want it.
_sessionizer() { tmux-sessionizer; zle reset-prompt }
zle -N _sessionizer
bindkey '^[f' _sessionizer
