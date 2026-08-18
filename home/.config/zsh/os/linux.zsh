# Linux overlay.

alias o='xdg-open'
alias oo='xdg-open .'

# Give Linux the pbcopy/pbpaste names macOS uses, so scripts and muscle memory
# carry across untouched. Wayland first, then X11, then a tmux fallback.
if command -v wl-copy >/dev/null; then
  alias pbcopy='wl-copy'
  alias pbpaste='wl-paste'
elif command -v xclip >/dev/null; then
  alias pbcopy='xclip -selection clipboard'
  alias pbpaste='xclip -selection clipboard -o'
elif command -v xsel >/dev/null; then
  alias pbcopy='xsel --clipboard --input'
  alias pbpaste='xsel --clipboard --output'
fi

# Package manager shortcuts for whichever one this distro uses.
if command -v apt >/dev/null; then
  alias pkgi='sudo apt install'
  alias pkgs='apt search'
  alias pkgu='sudo apt update && sudo apt upgrade'
elif command -v pacman >/dev/null; then
  alias pkgi='sudo pacman -S'
  alias pkgs='pacman -Ss'
  alias pkgu='sudo pacman -Syu'
elif command -v dnf >/dev/null; then
  alias pkgi='sudo dnf install'
  alias pkgs='dnf search'
  alias pkgu='sudo dnf upgrade'
fi

# Distros package these under different names; make `fd` and `bat` work anyway.
if command -v fdfind >/dev/null && ! command -v fd >/dev/null; then
  alias fd='fdfind'
fi
if command -v batcat >/dev/null && ! command -v bat >/dev/null; then
  alias bat='batcat'
fi
