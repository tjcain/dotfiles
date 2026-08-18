# WSL2 overlay, loaded on top of os/linux.zsh.

# Bridge the clipboard to Windows. clip.exe takes input; reading it back needs
# PowerShell, and the \r it returns has to be stripped or every paste ends up
# with stray carriage returns.
if command -v clip.exe >/dev/null; then
  alias pbcopy='clip.exe'
  pbpaste() { powershell.exe -NoProfile -Command Get-Clipboard 2>/dev/null | tr -d '\r'; }
fi

# Open files and folders with the Windows shell.
alias o='explorer.exe'
oo() { explorer.exe "$(wslpath -w "${1:-.}")"; }

# Windows PATH entries leak into WSL and make completion crawl, because every
# completion has to stat hundreds of .exe files across the 9p filesystem.
# Drop them, keeping only the interop binaries actually worth having.
if [[ -z "$WSL_KEEP_WIN_PATH" ]]; then
  path=(${path:#/mnt/c/*})
  for _win in /mnt/c/Windows/System32 /mnt/c/Windows; do
    [[ -d "$_win" ]] && path+=("$_win")
  done
  unset _win
  export PATH
fi

# Windows filesystem paths are slow over 9p. Work inside the Linux filesystem
# (~/ not /mnt/c) and this warning will never fire.
if [[ "$PWD" == /mnt/[a-z]/* ]]; then
  print -P "%F{yellow}note:%f you're on the Windows filesystem - expect slow git and file IO"
fi

# WSLg gives you a display; without it, tell tools not to try.
[[ -z "$DISPLAY" && ! -e /tmp/.X11-unix ]] && export DISPLAY=
