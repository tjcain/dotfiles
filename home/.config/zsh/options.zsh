# Shell behaviour and history.

# --- history ----------------------------------------------------------------
# One shared history file, appended to immediately so two terminals never
# clobber each other's history.
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000            # in memory
SAVEHIST=100000            # on disk
mkdir -p "${HISTFILE:h}"

setopt EXTENDED_HISTORY       # record timestamp and duration
setopt INC_APPEND_HISTORY     # write as you go, not at shell exit
setopt SHARE_HISTORY          # and read other shells' writes back
setopt HIST_IGNORE_DUPS       # don't record a command run twice in a row
setopt HIST_IGNORE_ALL_DUPS   # and drop older duplicates entirely
setopt HIST_IGNORE_SPACE      # a leading space keeps it out of history
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY            # expand !! but let me confirm before running
setopt HIST_FIND_NO_DUPS

# --- directories ------------------------------------------------------------
setopt AUTO_CD                # `foo/` alone cds into it
setopt AUTO_PUSHD             # every cd pushes onto the dir stack
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# --- completion + globbing --------------------------------------------------
setopt EXTENDED_GLOB          # ^ # ~ operators in globs
setopt NO_CASE_GLOB
setopt NUMERIC_GLOB_SORT
setopt COMPLETE_IN_WORD       # complete from the cursor, not end of word
setopt ALWAYS_TO_END
unsetopt FLOW_CONTROL         # free up ctrl-s / ctrl-q for keybindings

# --- safety + quality of life ----------------------------------------------
setopt INTERACTIVE_COMMENTS   # allow # comments when typing
setopt NO_BEEP
setopt NO_CLOBBER             # > won't overwrite; use >| when you mean it
unsetopt NOMATCH              # pass unmatched globs through instead of erroring
