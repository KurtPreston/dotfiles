# Dotfiles

A standard prompt, config, and aliases for bash, zsh, and fish shells.

## Installation

1. Clone the repository anywhere you prefer:
   ```bash
   mkdir ~/Code
   git clone git@github.com:KurtPreston/dotfiles.git ~/Code/dotfiles
   cd ~/Code/dotfiles
   ```

2. Run the installation script:
   ```bash
   ./install.sh
   ```

The script will:
- Create a symlink from `~/.dotfiles` to your cloned repository
- Create symlinks for the appropriate configuration files
- Back up any existing configuration files
- Install shared aliases
- Clone [NERDCommenter](https://github.com/preservim/nerdcommenter) on first install

## Features

### Vim and Neovim

Vim (including `vi` when it runs Vim) and Neovim share [one config](vim/vimrc)
and use built-in highlighting for `.json` and `.jsonc`. Trailing commas are
flagged in strict JSON but not in JSONC.

In JSONC and other languages that support comments, press `\c` followed by
`Space` to toggle comments on the current line or visual selection.

The installer links `~/.vimrc` and `~/.config/nvim/init.vim` (respecting
`XDG_CONFIG_HOME`). It leaves Neovim alone if you already have an `init.lua`.

### Prompt

Simple terminal prompt showing git branch, user, and dir.

The branch is green when clean, red when tracked files have unstaged or
conflicted changes, and gray while that's still being checked. The check runs
`git status` in the background (`bin/git-prompt-dirty`), so the prompt appears
right away even in large repos: zsh and fish recolor it in place when the
check finishes, while bash waits up to 0.1s and otherwise shows the result at
the next prompt.

In a [grove](https://github.com/KurtPreston/grove) project's root, outside any
worktree, the branch slot shows `[grove×N]`, where N is the number of
worktrees.

### Shared history

Commands are written to a single shared history file the moment they run, so
`Ctrl+R` (fzf) finds commands typed in *any* terminal. The `Up` arrow stays
local: it only walks the commands typed in *this* terminal, because other
sessions are never merged back into the current session's in-memory history.
Configured in `bash/history` and `zsh/history`. (Fish already shares history
across terminals natively.)

### direnv

If [direnv](https://direnv.net) is installed, its hook is loaded in bash, zsh,
and fish, so a directory's `.envrc` is loaded on `cd` in and unloaded on `cd`
out (run `direnv allow` once per `.envrc`). As direnv requires, the hook is
loaded last in each shell's config (`shared/direnv` for bash and zsh, the end of
`fish/config.fish` for fish).

### tmux

A minimal `tmux.conf` (symlinked to `~/.tmux.conf`) with sensible ergonomics.
The prefix is remapped from `Ctrl+b` to **`Ctrl+a`**.

| Binding | Action |
|---------|--------|
| `prefix \|` | Split pane vertically (in the current path) |
| `prefix -` | Split pane horizontally (in the current path) |
| `prefix h/j/k/l` | Move between panes (Vim style) |
| `prefix H/J/K/L` | Resize the current pane (repeatable) |
| `prefix r` | Reload `~/.tmux.conf` |

Also enables mouse support, 1-based gap-free window/pane numbering, a 50k-line
scrollback, faster escape-time for Vim/Neovim, true color, and a minimal status
bar.

Tab completion for the `tmux` command is provided in all three shells (bash,
zsh, and fish): the first argument completes tmux subcommands and their short
aliases (e.g. `attach`, `lsw`, `killp`), and arguments after `-t`/`-s` complete
the names of running tmux sessions.

### Tab completion

Completions live in a `completions/` directory per shell, one file per command,
and each loads only on that command's first Tab, so they add nothing to shell
startup:

| Shell | File | Loaded by |
|-------|------|-----------|
| bash | `bash/completions/<command>` | a stub in `bash/bashrc` that sources the file, then hands off to it |
| zsh | `zsh/completions/_<command>` (a `#compdef` function) | zsh's `compinit`, from `fpath` |
| fish | `fish/completions/<command>.fish` | fish, from `fish_complete_path` |

Tab completion for `docker` and `kubectl` comes from each CLI's own
`<cmd> completion <shell>` output (fish ships this already). Docker Desktop's
per-user CLI directory, `~/.docker/bin`, is added to the end of PATH when
present, so its own shell-config snippets aren't needed.

To add a completion, add a file for the command in all three directories.

### Aliases

| Alias | Command | Description |
|-------|---------|-------------|
| `c <DIR>` | `cd $CODE_HOME/<DIR>` | Quick jump to a repo in your ~/Code/ folder |
| `g` | `git` | Git command shorthand |
| `ga` | `git add` | Stage files for commit |
| `gb` | `git branch` | List or manage branches |
| `gc` | `git commit` | Commit staged changes |
| `gco` | `git checkout` | Switch branches or restore files |
| `gd` | `git diff` | Show unstaged changes |
| `gdc` | `git diff --cached` | Show staged changes |
| `gs` | `git status` | Show repository status |
| `gl` | `git log --oneline` | Show commit history in one line |
| `grr` | `git_recursive_reset` | Aggressively reset project and submodules |
| `gsi` | `git stash-index` | Stashes currently staged code |
| `gbc` | `git-branch-clean` | Clean local/remote branches merged (incl. squash, or via a merged GitHub PR) into remote default |
| `gbcl` | `git-branch-clean-local` | Clean local branches merged (incl. squash, or via a merged GitHub PR) into remote default |
| `gbcr` | `git-branch-clean-remote` | Clean remote branches merged (incl. squash, or via a merged GitHub PR) into remote default |
| `cr` | `cd_git_root` | Change to git repository root |
| `l` | `ls -al` | List all files with details |
| `reload` | `source ~/.dotfiles/*/config` | Reload shell configuration |

### Functions

| Function | Description |
|----------|-------------|
| `killport <PORT>` | Kill process listening on a specific port |
| `git_recursive_reset` | Aggressively reset project and submodules (honors `$GRR_IGNORE`) |
| `git stash-index` | Stashes currently staged code |

> **`git_recursive_reset` / `grr`**: Set the `GRR_IGNORE` environment variable to a colon-separated list of filenames or patterns that should never be removed by `git clean`. This is useful for keeping machine-specific files. For example, add `export GRR_IGNORE="myPersistentConfig.json:local-notes.md"` to your local shell config. The defaults (`.env` and `.vscode/settings.json`) are always preserved.

### Worktrees (`grove`)

The worktree workflow tool formerly bundled here now lives in its own
repo: [grove](https://github.com/KurtPreston/grove) (command `grove`).
These dotfiles automatically source grove's shell integration when it is installed
at `$CODE_HOME/grove` (see [`shared/functions`](shared/functions) and
[`fish/functions.fish`](fish/functions.fish)), load branch-name tab completion from
the same checkout via each shell's `completions/` grove file, and the tmux window colors in
[`tmux/tmux.conf`](tmux/tmux.conf) read the `@grove_bg`/`@grove_fg` options grove's
`tmux` recipe sets. Install grove from its repo to get the `grove` command.

## Structure

```
dotfiles/
├── install.sh          # Installation script
├── bin/                # Executable scripts
├── bash/               # Bash-specific configuration
│   ├── bashrc         # Non-login shell configuration
│   ├── bash_profile   # Login shell configuration
│   └── completions/   # Tab completion, loaded on first Tab
├── zsh/                # Zsh-specific configuration
│   ├── zshrc          # Zsh configuration
│   └── completions/   # Tab completion, loaded on first Tab
├── fish/               # Fish-specific configuration
│   ├── config.fish    # Fish configuration
│   └── completions/   # Tab completion, loaded on first Tab
└── shared/             # Shared configuration
    └── aliases         # Cross-shell aliases
```

## Local overrides

Any config you don't want stored in the repo, such as environment variables or local aliases can be put in a file `~/.localrc`.

Over SSH the prompt shows the hostname. To show a shorter name instead, set
`PROMPT_HOST` in `~/.localrc` on that server, e.g. `export PROMPT_HOST=web1`.

To pass extra flags to zsh's `compinit`, set `COMPINIT_FLAGS` in `~/.localrc`.
For example, `export COMPINIT_FLAGS=-u` skips the insecure-directory check, which
flags Homebrew's completions on a machine where another user ran `brew install`.

## PATH order

`shared/env` sets up PATH first; the other `shared/*` files then add their own
directories and hooks (mise, nvm, rbenv, rvm), and `~/.localrc` runs after them. The
direnv hook (`shared/direnv`) loads last, so an `.envrc`'s `PATH_add`
entries take precedence inside that directory.

## Adding Aliases

Add your aliases to `shared/aliases`. This file is sourced by all shells, so you can write aliases that work across bash, zsh, and fish.

For functions designed to work in a specific shell,
- **Bash**: Add bash-specific configuration to `bash/bashrc` or `bash/bash_profile`
- **Zsh**: Add zsh-specific configuration to `zsh/zshrc`
- **Fish**: Add fish-specific configuration to `fish/config.fish`