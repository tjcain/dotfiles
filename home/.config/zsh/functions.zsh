# Functions. The fzf-based ones are carried over from the old dotfiles and
# rewritten against current fzf/bat/rg.

# Make a directory and step into it.
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# Fuzzy-find a file and open it in $EDITOR.
fe() {
  local file
  file=$(fzf --query="$1" --select-1 --exit-0 \
             --preview 'bat --style=numbers --color=always --line-range=:500 {} 2>/dev/null || cat {}')
  [[ -n "$file" ]] && "$EDITOR" "$file"
}

# Grep the tree, then open the chosen match on its exact line.
fge() {
  [[ $# -eq 0 ]] && { echo "usage: fge <pattern>" >&2; return 1; }
  local match file line
  match=$(rg --color=never --line-number --no-heading --smart-case "$1" \
            | fzf --delimiter=: \
                  --preview 'bat --style=numbers --color=always --highlight-line={2} --line-range=$(( {2} > 10 ? {2} - 10 : 1 )): {1}')
  [[ -z "$match" ]] && return
  file=${match%%:*}; line=${${match#*:}%%:*}
  "$EDITOR" "+$line" "$file"
}

# Browse git log; enter shows the full commit.
fgl() {
  local out sha
  out=$(git log --graph --color=always \
          --format='%C(auto)%h%d %s %C(black)%C(bold)%cr %C(blue)<%an>' "$@" \
        | fzf --ansi --no-sort --reverse --tiebreak=index \
              --preview 'grep -o "[a-f0-9]\{7,\}" <<< {} | head -1 | xargs -I@ git show --color=always @')
  sha=$(grep -o "[a-f0-9]\{7,\}" <<< "$out" | head -1)
  [[ -n "$sha" ]] && git show "$sha"
}

# Fuzzy switch git branch, local or remote.
fbr() {
  local branch
  branch=$(git branch --all --sort=-committerdate --format='%(refname:short)' \
           | grep -v '^origin/HEAD' | fzf --preview 'git log --oneline --color=always -20 {}')
  [[ -n "$branch" ]] && git switch "${branch#origin/}"
}

# Fuzzy cd, anywhere below here.
fcd() {
  local dir
  dir=$(fd --type d --hidden --exclude .git "${1:-}" 2>/dev/null || find . -type d -not -path '*/.git/*')
  dir=$(echo "$dir" | fzf --preview 'eza --tree --level=2 --color=always {} 2>/dev/null || ls {}')
  [[ -n "$dir" ]] && cd "$dir"
}

# Kill a process picked from a list.
fkill() {
  local pid
  pid=$(ps -eo pid,ppid,%cpu,%mem,comm,args | sed 1d | fzf --multi --header='select process(es) to kill' | awk '{print $1}')
  [[ -n "$pid" ]] && echo "$pid" | xargs kill "${1:--15}"
}

# Turn a phrase into a url-safe slug.
slugify() { echo "$*" | sed -e 's/[^[:alnum:]]/-/g' | tr -s '-' | tr '[:upper:]' '[:lower:]'; }

# Remove every container, running or not.
docker-gtfo() { docker ps -aq | xargs -r docker rm -f; }

# Extract any archive without remembering the flags.
extract() {
  [[ -f "$1" ]] || { echo "extract: '$1' is not a file" >&2; return 1; }
  case "$1" in
    *.tar.bz2|*.tbz2) tar xjf "$1"   ;;
    *.tar.gz|*.tgz)   tar xzf "$1"   ;;
    *.tar.xz)         tar xJf "$1"   ;;
    *.tar)            tar xf  "$1"   ;;
    *.zip)            unzip   "$1"   ;;
    *.gz)             gunzip  "$1"   ;;
    *.bz2)            bunzip2 "$1"   ;;
    *.7z)             7z x    "$1"   ;;
    *)                echo "extract: don't know how to handle '$1'" >&2; return 1 ;;
  esac
}

# Serve the current directory over http.
serve() { python3 -m http.server "${1:-8000}"; }

# Show what's listening on a port.
port() {
  [[ -z "$1" ]] && { echo "usage: port <number>" >&2; return 1; }
  lsof -nP -iTCP:"$1" -sTCP:LISTEN
}

# Jump to the root of the current git repo.
groot() { cd "$(git rev-parse --show-toplevel 2>/dev/null)" || echo "not in a git repo" >&2; }

# Scratch git repo in a temp dir - for trying something without ceremony.
gtmp() {
  local d; d=$(mktemp -d)
  git init -q "$d" && cd "$d" && echo "scratch repo: $d"
}
