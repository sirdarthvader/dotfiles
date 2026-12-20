#!/bin/bash
# ============================================================
# DOTFILES SETUP SCRIPT
# Run this on a new machine: ./setup.sh
# ============================================================

set -e
echo "🚀 Setting up your dev environment..."

# ── macOS only ────────────────────────────────────────────
if [ "$(uname -s)" != "Darwin" ]; then
  echo "This setup is for macOS."
  exit 1
fi

# ── Install tools ─────────────────────────────────────────
# Install Homebrew if missing
if ! command -v brew &> /dev/null; then
  echo "📦 Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# A fresh install isn't on PATH yet (Apple Silicon: /opt/homebrew, Intel: /usr/local); put it there
# for this script and for every login shell (Ghostty starts tmux from a login shell).
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [ -x "$b" ]; then
    eval "$("$b" shellenv)"
    grep -qF "$b shellenv" ~/.zprofile 2>/dev/null || echo "eval \"\$($b shellenv)\"" >> ~/.zprofile
    break
  fi
done

echo "📦 Installing CLI tools..."
brew install neovim tmux fzf fd ripgrep zoxide yazi lazygit node tree-sitter-cli eza bat starship mise imagemagick jq git-delta shellcheck
brew install --cask font-fira-code
[ -d /Applications/Ghostty.app ] || brew install --cask ghostty

# ── oh-my-zsh + the two plugins zsh/zshrc loads ───────────
# KEEP_ZSHRC: the installer must not replace ~/.zshrc (it gets linked to zsh/zshrc below).
if [ ! -d ~/.oh-my-zsh ]; then
  echo "📦 Installing oh-my-zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ZSH_PLUGINS=~/.oh-my-zsh/custom/plugins
[ -d $ZSH_PLUGINS/zsh-autosuggestions ] ||
  git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions $ZSH_PLUGINS/zsh-autosuggestions
[ -d $ZSH_PLUGINS/fast-syntax-highlighting ] ||
  git clone --depth 1 https://github.com/zdharma-continuum/fast-syntax-highlighting $ZSH_PLUGINS/fast-syntax-highlighting

# ── Get the directory this script lives in ────────────────
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Symlink configs ───────────────────────────────────────
echo "🔗 Linking config files..."

# Helper: back up an existing real (non-symlink) path before linking
backup_if_real() {
  if [ -e "$1" ] && [ ! -L "$1" ]; then
    mv "$1" "$1.backup-$(date +%Y%m%d-%H%M%S)"
    echo "   ↳ Backed up existing $1"
  fi
}

# Neovim — symlink the entire config directory
mkdir -p ~/.config
backup_if_real ~/.config/nvim
ln -sfn "$DOTFILES_DIR/nvim" ~/.config/nvim
echo "   ✓ Neovim config linked"

# Ghostty — symlink the entire config directory
mkdir -p ~/.config
backup_if_real ~/.config/ghostty
ln -sfn "$DOTFILES_DIR/ghostty" ~/.config/ghostty
echo "   ✓ Ghostty config linked"

# tmux — symlink the whole config dir (config + widget scripts) and the legacy path
backup_if_real ~/.config/tmux
ln -sfn "$DOTFILES_DIR/tmux" ~/.config/tmux
backup_if_real ~/.tmux.conf
ln -sfn "$DOTFILES_DIR/tmux/tmux.conf" ~/.tmux.conf
echo "   ✓ tmux config + widgets linked"

# Shell config — symlink the whole zshrc
backup_if_real ~/.zshrc
ln -sfn "$DOTFILES_DIR/zsh/zshrc" ~/.zshrc
echo "   ✓ Shell config linked"

# bat — Tokyo Night theme (also used by delta)
backup_if_real ~/.config/bat
ln -sfn "$DOTFILES_DIR/bat" ~/.config/bat
bat cache --build >/dev/null
echo "   ✓ bat theme linked"

# lazygit — Claude commands in the files panel (Ctrl+a commit message, Ctrl+y hook failures)
LG_DIR="$(lazygit --print-config-dir 2>/dev/null || echo "$HOME/Library/Application Support/lazygit")"
mkdir -p "$LG_DIR"
backup_if_real "$LG_DIR/config.yml"
ln -sfn "$DOTFILES_DIR/lazygit/config.yml" "$LG_DIR/config.yml"
echo "   ✓ lazygit config linked"

# Starship prompt (zsh/zshrc points STARSHIP_CONFIG at ~/.config/starship/starship.toml)
backup_if_real ~/.config/starship
ln -sfn "$DOTFILES_DIR/starship" ~/.config/starship
echo "   ✓ Starship prompt linked"

# git diffs through delta (side by side, Tokyo Night). Only display settings: name/email stay per machine.
if command -v delta &> /dev/null; then
  git config --global core.pager delta
  git config --global interactive.diffFilter 'delta --color-only'
  git config --global delta.navigate true
  git config --global delta.side-by-side true
  git config --global delta.line-numbers true
  git config --global delta.syntax-theme tokyonight_night
  git config --global merge.conflictstyle zdiff3
  echo "   ✓ git uses delta for diffs"
fi
# ── tmux plugin manager (TPM) ────────────────
# The tmux config loads plugins from ~/.tmux/plugins; clone TPM so they work.
if [ ! -d ~/.tmux/plugins/tpm ]; then
  echo "📦 Installing TPM (tmux plugin manager)..."
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
  echo "   ✓ TPM installed (open tmux and press prefix + I to install plugins)"
fi
# ── Install Claude Code CLI ───────────────────────────────
if ! command -v claude &> /dev/null; then
  echo "📦 Installing Claude Code CLI..."
  npm install -g @anthropic-ai/claude-code
fi

# Mermaid diagrams rendered inline in nvim markdown (snacks.image)
if ! command -v mmdc &> /dev/null; then
  npm install -g @mermaid-js/mermaid-cli
fi

# Claude Code: link hook + status line scripts, then merge claude/settings.json (status line,
# git guardrail, tmux notify hook, permission allowlist) into ~/.claude/settings.json without
# touching anything else in it. Safe to re-run.
mkdir -p ~/.claude
backup_if_real ~/.claude/hooks
ln -sfn "$DOTFILES_DIR/claude/hooks" ~/.claude/hooks
ln -sfn "$DOTFILES_DIR/claude/statusline.sh" ~/.claude/statusline.sh
[ -f ~/.claude/settings.json ] || echo '{}' > ~/.claude/settings.json
cp ~/.claude/settings.json ~/.claude/settings.json.backup
jq -s '.[0] as $add | .[1]
  | .statusLine = $add.statusLine
  | .permissions.allow = (((.permissions.allow // []) + $add.permissions.allow) | unique)
  | reduce ($add.hooks | to_entries[]) as $e (.; .hooks[$e.key] = (((.hooks[$e.key] // []) + $e.value) | unique))' \
  "$DOTFILES_DIR/claude/settings.json" ~/.claude/settings.json > ~/.claude/settings.json.tmp &&
  mv ~/.claude/settings.json.tmp ~/.claude/settings.json
echo "   ✓ Claude Code hooks, status line and permissions merged"

# Ignore Claude/wt worktrees (<repo>/.claude/worktrees) and Claude's per-machine permissions in every
# repo. The worktrees line also keeps Nx from seeing a worktree's projects as duplicates.
mkdir -p ~/.config/git
for pattern in '**/.claude/worktrees/' '**/.claude/settings.local.json'; do
  grep -qxF "$pattern" ~/.config/git/ignore 2>/dev/null || echo "$pattern" >> ~/.config/git/ignore
done

# ── Done! ─────────────────────────────────────────────────
echo ""
echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "  1. Restart your terminal (or run: source ~/.zshrc)"
echo "  2. Open nvim — plugins will auto-install on first launch"
echo "  3. Run :Copilot auth inside Neovim to sign in to GitHub Copilot"
echo "  4. Run 'claude auth login' in terminal to sign in to Claude Code, then /mcp inside Claude to connect Jira + GitHub"
echo "  5. Open Ghostty (auto-attaches tmux), then prefix + I to install tmux plugins; use 't' or prefix + f to open a project"
echo "  6. Set your git name/email and mise runtimes by hand: README.md, 'Not in this repo'"
echo "  7. Work machine only: put work aliases and certificates in ~/.zshrc.local (README.md, 'Work settings')"
echo ""
