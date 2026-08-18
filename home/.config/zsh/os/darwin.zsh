# macOS overlay.

# Prefer GNU coreutils when they're installed, so that ls/sed/awk/date behave
# the same here as they do on Linux. This is the single biggest source of
# "works on my Mac, breaks in CI" script bugs.
if [[ -n "$HOMEBREW_PREFIX" ]]; then
  for _gnu in coreutils findutils gnu-sed gawk grep; do
    [[ -d "$HOMEBREW_PREFIX/opt/$_gnu/libexec/gnubin" ]] && \
      path=("$HOMEBREW_PREFIX/opt/$_gnu/libexec/gnubin" $path)
    [[ -d "$HOMEBREW_PREFIX/opt/$_gnu/libexec/gnuman" ]] && \
      manpath=("$HOMEBREW_PREFIX/opt/$_gnu/libexec/gnuman" $manpath)
  done
  unset _gnu
  export PATH MANPATH
fi

# Java, if a JDK is installed via brew.
[[ -x /usr/libexec/java_home ]] && export JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)"

alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder'
alias showfiles='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'
alias hidefiles='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
alias o='open'
alias oo='open .'

# Strip the "downloaded from the internet" quarantine flag.
alias unquarantine='xattr -d com.apple.quarantine'
