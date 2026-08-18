# dotfiles

macOS, Linux and WSL2. One repo, one command.

```sh
git clone git@github.com:tjcain/dotfiles.git ~/projects/dotfiles
cd ~/projects/dotfiles
./install
```

Re-runnable at any time. Anything it replaces is moved to
`~/.dotfiles-backup/<timestamp>/` first, never deleted.

```sh
./install --dry-run       # show what would happen, change nothing
./install --minimal       # shell, nvim, tmux, git only (servers, containers)
./install --no-packages   # link config, install nothing
```

## What you get

| | |
|---|---|
| Shell | zsh, no framework. starship prompt, autosuggestions, syntax highlighting |
| Editor | Neovim, hand-rolled on lazy.nvim. LSP for Go, TypeScript, Python, Dart, Markdown |
| Multiplexer | tmux, with a fuzzy project switcher |
| Terminal | WezTerm, one Lua config for all three platforms |
| Git | XDG config, delta pager, per-directory identities |
| Agents | one `AGENTS.md` shared by Claude, Codex and opencode |
| Practice | `scratch`, for interview practice with a working test loop |

## Layout

```
install              entry point, detects OS and package manager
lib/                 install helpers and per-distro package names
bin/                 scripts that end up on PATH
  dev                open a project in the three-pane working layout
  scratch            throwaway projects with a test harness ready
  tmux-sessionizer   fuzzy project picker, one tmux session per project
Brewfile             macOS packages
AGENTS.md            agent policy, symlinked into every agent's config dir
home/                the config itself, symlinked into $HOME
  .zshenv            points zsh at .config/zsh
  .config/zsh/       shell, split by concern, with per-OS overlays
  .config/nvim/      editor
  .config/tmux/      multiplexer
  .config/wezterm/   terminal
  .config/git/       git
```

The files under `home/` are the real files. `./install` symlinks them into
place, so editing them here changes your live config immediately, with no
rebuild step. Only run `./install` again when you add a *new* file or a new
package.

## How portability works

The shell config is a portable core plus one overlay per platform, in
`home/.config/zsh/os/`. Exactly one is loaded:

- `darwin.zsh` puts GNU coreutils ahead of the BSD ones, so scripts behave the
  same here as in CI.
- `linux.zsh` provides `pbcopy`/`pbpaste` aliases and package manager
  shortcuts, and papers over Debian's `fdfind`/`batcat` naming.
- `wsl.zsh` bridges the clipboard to Windows and strips the Windows entries out
  of `PATH`, which otherwise make completion crawl.

Nothing in the core assumes Homebrew, a path under `/opt`, or macOS.

WezTerm reads the same `wezterm.lua` on all three platforms. On Windows it
launches straight into WSL; edit the distribution name in that file to match
`wsl -l -q`.

## Machine-specific settings

These are gitignored by design. Nothing secret belongs in this repo.

| File | For |
|---|---|
| `~/.config/zsh/local.zsh` | env vars, API keys, per-machine PATH. Copy `local.zsh.example` |
| `~/.config/git/config-keel` | work git identity, included for repos under `~/keel/` |
| `~/.config/git/config-work` | another work identity, for repos under `~/work/` |
| `~/.config/tmux/local.conf` | tmux overrides |

## Interview practice

```sh
scratch -p go two-sum      # ~/scratch/practice/go/two-sum, opens in nvim
scratch py                 # an unnamed Python scratch project
scratch -l                 # list what you have
```

Each one gets a runnable test file, so the loop is immediate: `<leader>ta` runs
the tests from inside Neovim.

`AGENTS.md` tells coding agents that anything under `~/scratch/practice/` is
deliberate practice, and that they must not write the solution. They will
review, question, and hint. That way you can keep an agent in the next pane
without it doing the part you are trying to get good at again.

## Working layout

```sh
dev                  # this directory
dev ~/keel/thing     # that one
dev -p               # fuzzy-pick a project first
dev -A               # no agent, just a shell
```

```
+----------------+--------+
|                | agent  |
|     editor     +--------+
|                | shell  |
+----------------+--------+
```

One tmux session per project, named after the directory. Re-running `dev`
against a live session just attaches to it: it only types commands into panes
on first creation, so it will never type `nvim .` into an nvim you already have
open.

## Keys worth knowing

Leader is `<space>`. Press it and pause: which-key shows what can follow.

| | |
|---|---|
| `<leader>ff` / `<leader>fg` | find files / grep project |
| `<leader>tt` / `<leader>ta` | test this file / test everything |
| `<leader>cf` | format buffer |
| `gd` `gr` `K` | definition, references, hover |
| `-` | file explorer at the current file |
| `s` | flash jump anywhere on screen |
| `alt-f` | fuzzy project switcher (shell) |
| `prefix-f` | same, inside tmux |
| `prefix-G` | lazygit popup |

## Credits

Structure and several ideas, including the shared `AGENTS.md`, are adapted from
[kunchenguid/dotfiles](https://github.com/kunchenguid/dotfiles), which manages
the same problem with nix-darwin.
