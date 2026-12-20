# dotfiles

The best OG dot files setup of all time!

A terminal-first setup on macOS: **Ghostty → tmux → Neovim (LazyVim) + Claude Code**, with zsh, lazygit,
fzf, bat, eza, zoxide and yazi around it. One tmux session per project, one Claude per task, and git
worktrees so parallel tasks never touch each other.

Every key and command is in **[`nvim/CHEATSHEET.md`](nvim/CHEATSHEET.md)**. Start with its Part 1: seven
short lessons, one a day. Part 2 is the full reference.

## What's in here

`setup.sh` links each folder to where the tool looks for it, so editing either path edits the repo.

| Folder | Linked to | What |
| --- | --- | --- |
| `zsh/zshrc` | `~/.zshrc` | oh-my-zsh, starship, aliases, fzf/bat/eza/zoxide, `wt` / `wtls` / `wtrm` / `wtclean`, the per-repo environment (GitHub account, worktree `PORT`). Loads `~/.zshrc.local` last, if it exists |
| `tmux/` | `~/.config/tmux`, `~/.tmux.conf` | Config (prefix `Ctrl+a`), project sessionizer, AI pane, agent states and board (`ai-notify.sh`, `ai-board.sh`), Claude history and resume after a restart (`ai-history.sh`, `ai-restore.sh`), scratch popup, close-project cleanup, daily AI notes (`notes.sh`), worktrees (`wt.sh`), sends to Claude (`ai-send.sh`), PR status, GitHub account per repo (`gh-for.sh`, `dir-env.sh`) |
| `nvim/` | `~/.config/nvim` | LazyVim config + the cheatsheet |
| `ghostty/` | `~/.config/ghostty` | Eldritch theme (`themes/Eldritch`), keys, auto-attach to tmux, shuffled wallpaper, two looks (`Cmd+Shift+L`: wallpaper or glass) |
| `starship/` | `~/.config/starship` | Prompt |
| `lazygit/config.yml` | lazygit's config folder | Claude commands: `Ctrl+g` commit message, `Ctrl+y` send hook failures |
| `bat/` | `~/.config/bat` | Eldritch theme for bat and for git diffs (delta) |
| `claude/hooks/`, `claude/statusline.sh` | `~/.claude/hooks`, `~/.claude/statusline.sh` | Git guardrail hook (and its test cases), prompt log hook (daily AI notes), status line |
| `claude/settings.json` | merged into `~/.claude/settings.json` | Status line, hooks, permission allowlist (the rest of your settings stay) |
| `Brewfile` | (read by `setup.sh`) | Every tool `setup.sh` installs with Homebrew |
| `doctor.sh`, `Makefile` | (run them here) | `make doctor` checks the setup; `make check` lints and tests before a commit |

`setup.sh` also installs the tools in `Brewfile` with Homebrew (`brew bundle`, leaving installed ones as they are), oh-my-zsh and its two plugins, TPM and Claude Code. It sets
git's diff display to delta, and adds two lines to the global git ignore (`~/.config/git/ignore`):
`**/.claude/worktrees/` and `**/.claude/settings.local.json`.

## Set up a new machine

1. **Install git** (it comes with the Xcode command line tools): `xcode-select --install`.
2. **Clone to the same path** as on the first machine (the git identity rule below relies on it):
   ```sh
   mkdir -p ~/Documents/personal && cd ~/Documents/personal
   git clone https://github.com/sirdarthvader/dotfiles.git && cd dotfiles
   ```
3. **Run the setup**: `./setup.sh`. You can run it again; an existing real file or folder is
   moved to `<name>.backup-<date>` before it's replaced by a link, and `~/.claude/settings.json` is backed up
   to `settings.json.backup` before the merge.
4. **Open Ghostty.** It starts tmux. Press `Ctrl+a` then `I` (capital i) to install the tmux plugins.
5. **Open `nvim` once** so the plugins install, then `:Copilot auth`.
6. **Sign in to Claude**: `claude auth login`, then `/mcp` inside Claude to connect Jira and GitHub.
7. **Sign in to GitHub**: `gh auth login` (once per account; see "GitHub account per repo" below).
8. **Check it**: `make doctor` (see "Check it worked").

### Not in this repo (on purpose; do these by hand)

The repo is public, so it holds nothing personal, secret or work-internal.

- **Git identity**: `git config --global user.name "…"` and `user.email`. The first machine also has
  `[includeIf "gitdir:~/Documents/personal/"] path = ~/.gitconfig-personal` for a personal email in that folder.
- **Runtimes through mise** (`~/.config/mise/config.toml`): node, pnpm, and Java for nvim's Java support:
  `mise use -g java@corretto-21` (projects build on it) and `mise install java@corretto-25` (jdtls runs on it).
  Work registries and mirrors (npm, Maven) go in this file and in `~/.npmrc`, not here.
- **Wallpapers**: put `.png` / `.jpg` files in `~/Wallpapers` (`Cmd+Shift+B` in Ghostty picks the next one).
  Without that folder, Ghostty just has no background image. `Cmd+Shift+L` switches between this wallpaper
  look and a glass look (the macOS desktop shows through, blurred; black in full screen). The choice is kept
  in `ghostty/look.conf`, which git ignores, so switching never changes `ghostty/config`.
- **Other apps' hooks**: iTerm2, Orca and similar tools add their own hooks to `~/.claude/settings.json`
  when you install them. They are left alone by the merge.
- **Work settings**: see the next section.
- **GitHub account per repo**: `~/.config/gh-accounts`, one `<owner> <gh account>` line per GitHub owner
  (globs work, like `my-company-*`). PR status, `Ctrl+a F` and nvim's GitHub pickers then use that account
  for those repos, whatever account `gh auth switch` made active, and so do your shells and Claude panes
  (`GH_TOKEN` follows the repo you are in). Without the file, the active account is used.
- **Daily AI notes** are written to `~/notes/ai/<repo>/<date>.md` (made on first use; they hold your
  prompts, so they stay out of this repo). Dictating in the notes popup (`Ctrl+a v`, then `Ctrl+d`) needs
  `vox` on PATH (a separate local Whisper CLI, installed by hand); without it, type, or use `/voice` in Claude.

### Work settings (work machine only)

Everything that belongs to work lives in **`~/.zshrc.local`**, which `zsh/zshrc` loads last if it exists.
It is not in this repo. A machine without the file (a personal Mac) gets only the shared settings.

Put there: company aliases and project shortcuts, the corporate proxy's certificate exports
(`SSL_CERT_FILE`, `NODE_EXTRA_CA_CERTS`...), internal org or registry names, and Rancher Desktop's PATH block.

Rancher Desktop adds its block to `~/.zshrc` (this repo's `zsh/zshrc`) on its own. To stop that, set
Preferences → Application → Environment to **Manual**, and keep the block in `~/.zshrc.local`. If the block
shows up in `git status` anyway, move it to `~/.zshrc.local` and don't commit it.

### Check it worked

In a new Ghostty window, in this repo: **`make doctor`**. It checks, and changes nothing:

- every link `setup.sh` makes, and every tool in `Brewfile` (plus `gh` being new enough, and which `gh` comes first);
- tmux: plugins loaded, sessions saved in the last 30 minutes, the AI keys bound;
- Claude Code: every hook and the status line in `~/.claude/settings.json`, and the git guard's test cases;
- git (delta, the global ignore lines, your identity), each GitHub account in `~/.config/gh-accounts`, and how
  fast zsh starts.

Each line is `✓` fine, `!` worth a look, or `✗` broken, with the fix beside it. It exits 1 when anything is broken.

Then `t` (or `Ctrl+a` `f`) opens the project picker, and `Ctrl+a` `a` opens Claude beside nvim. Sessions are
saved every 15 minutes and come back after a restart, each Claude on its own conversation.

## Before a commit

`make check` lints the shell scripts (shellcheck, which also covers `doctor.sh`), checks `zsh/zshrc` parses, and runs the git guard hook
against `claude/hooks/block-dangerous-git.cases`. Add a line to that file when you change the hook.

## Parallel tasks with git worktrees

One task = one worktree = one branch = one tmux session = one Claude. They can't see each other's files.
`wt --help` shows every option.

1. In a shell in the repo, start the task:
   - **`wt <name>`**: a new branch `worktree-<name>` in `<repo>/.claude/worktrees/<name>`, off origin's default
     branch (the layout `claude -w <name>` uses). `--from <ref>` starts it from another branch, a commit, or a
     branch that is only on origin.
   - **`wt --pr 123`**: check out PR #123's branch, to review it or fix it (worktree `pr-123`).
   - **`wt --issue 45`**: a new branch for issue #45, with Claude started on the issue (worktree `issue-45`).
   - Add **`-p "<task>"`** to any of them: Claude opens beside nvim with the task as its first message.

   It copies the gitignored files a fresh checkout lacks (`.env*`, `.claude/settings.local.json`, and what
   `.worktreeinclude` lists) as instant APFS clones, and opens session `<repo>@<name>` with windows `code`
   (nvim), `run` and `shell`. Each worktree gets its **own `PORT`** (3001, 3002…), so dev servers that read
   `PORT` don't clash; `PORT` and `ORCA_ROOT_PATH` / `ORCA_WORKTREE_PATH` / `ORCA_WORKSPACE_NAME` are set in
   its session and in any shell that `cd`s into it.
2. Switch tasks with `Ctrl+a` `f` (picker), `Ctrl+a` `S` (last session) or `Ctrl+a` `b` (agent board). Each tab
   shows its Claude's state (`⟳` working, `●` needs you, `✓` done, `✗` error).
3. **`wtls`** lists every worktree of the repo: branch, uncommitted changes, commits ahead and behind
   origin's default branch, PR state, Claude's state and port.
4. When the work is merged, from the main repo: **`wtrm <name>`** removes one (git refuses if there are
   uncommitted changes), closes its sessions and hidden Claude pane, frees its port, and deletes the branch if
   it's merged. **`wtclean`** finds every merged worktree (merged into the default branch, or its PR merged
   on GitHub), shows the list, and removes them all after one `y`. It keeps any with uncommitted changes, and
   ones that never got a commit of their own.

### orca.yaml: let the repo set its worktrees up

A repo can put an `orca.yaml` at its root, the same file the Orca app reads, so a repo set up for one works
in both. Every key is optional:

```yaml
scripts:
  setup: |                        # runs in the run window of a new worktree (bash, stops at the first error)
    pnpm install
    cp "$ORCA_ROOT_PATH/.env.local" .
  archive: docker compose down    # runs in the worktree before wtrm removes it; if it fails, wtrm asks
setupAgentStartupPolicy: wait-for-setup   # a Claude started with -p waits until setup succeeds
defaultTabs:                      # windows to open in place of "shell"
  - title: dev
    command: pnpm dev
    color: "#37f499"
worktree:
  sharedDirectories:              # gitignored folders linked from the main checkout, not copied
    - .cache
```

Setup, the startup policy and the tabs come from the new worktree's own `orca.yaml`; the archive script and
shared folders come from the main checkout's. Without a setup script, `pnpm install` runs when the repo has
`pnpm-lock.yaml`. `wt` reads the file with the Ruby that comes with macOS (or `yq` if Ruby is missing).

Still shared between worktrees: anything outside the repo (`~/.claude`, Docker, local services) and the pnpm
store (that part is good: installs are fast). Nested worktrees are safe in Nx monorepos: Nx respects the global
git ignore, so it doesn't see a worktree's projects as duplicates.
