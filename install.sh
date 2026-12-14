#!/bin/bash
# Dotfiles installer — brew bundle, stow, and manual symlinks

set -e

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES"

# ── Helper ────────────────────────────────────────────────────────────
case "${1:-}" in
  "") links_only=false ;;
  --links-only) links_only=true ;;
  *) echo "Usage: bash install.sh [--links-only]" >&2; exit 2 ;;
esac

backup() {
  local dst="$1" dir
  dir=$(mktemp -d "$dst.backup.XXXXXXXX")
  mv "$dst" "$dir/"
  echo "  Backed up $dst in $dir"
}

link() {
  local src="$1" dst="$2"
  if [[ ! -e "$src" ]]; then
    echo "Missing source: $src" >&2
    return 1
  fi
  if [[ -L "$dst" && "$dst" -ef "$src" ]]; then
    return 0
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    backup "$dst"
  fi
  ln -s "$src" "$dst"
  echo "  $dst -> $src"
}

# Split legacy whole-directory links before installing individual files.
config_dir() {
  local dst="$HOME/.config/$1" src="$DOTFILES/$1"
  if [[ -L "$dst" ]]; then
    if [[ ! "$dst" -ef "$src" ]]; then
      echo "Unexpected config symlink: $dst" >&2
      return 1
    fi
    backup "$dst"
  fi
  mkdir -p "$dst"
}

# ── Brew bundle ───────────────────────────────────────────────────────
if "$links_only"; then
  echo "Skipping dependencies."
elif command -v brew &> /dev/null; then
  echo "Installing dependencies from Brewfile..."
  brew bundle --file="$DOTFILES/Brewfile"
  echo "Done."
else
  echo "Homebrew not found — skipping brew bundle"
fi

# ── Stow (aerospace, btop, ghostty, nvim, scripts, starship) ─────────
echo ""
echo "Running stow..."
mkdir -p ~/.config/btop ~/.config/nvim
stow .
echo "Done."

legacy_omniwm=false
if [[ -L ~/.config/omniwm && ~/.config/omniwm -ef "$DOTFILES/omniwm" ]]; then
  legacy_omniwm=true
fi
config_dir omniwm
link "$DOTFILES/omniwm/init.luau" ~/.config/omniwm/init.luau
link "$DOTFILES/omniwm/settings.luau" ~/.config/omniwm/settings.luau
# Preserve the shell and type definitions from older directory installs.
for item in shell omniwm-config.d.luau; do
  if "$legacy_omniwm" && [[ -e "omniwm/$item" && ! -e ~/.config/omniwm/"$item" && ! -L ~/.config/omniwm/"$item" ]]; then
    mv "omniwm/$item" ~/.config/omniwm/
  fi
done

config_dir rex
link "$DOTFILES/rex/init.lua" ~/.config/rex/init.lua
link "$DOTFILES/rex/Catppuccin Mocha" ~/.config/rex/"Catppuccin Mocha"

# ── Zsh ───────────────────────────────────────────────────────────────
echo ""
echo "Setting up zsh..."
mkdir -p ~/.config/zsh
link "$DOTFILES/zsh/zshrc"             ~/.config/zsh/.zshrc
link "$DOTFILES/zsh/zshenv"            ~/.config/zsh/.zshenv
link "$DOTFILES/zsh/zshenv.bootstrap"  ~/.zshenv
echo "Done."

# ── Tmux ──────────────────────────────────────────────────────────────
echo ""
echo "Setting up tmux..."
mkdir -p ~/.config/tmux
link "$DOTFILES/tmux/tmux.conf"       ~/.config/tmux/tmux.conf
link "$DOTFILES/tmux/tmux.reset.conf" ~/.config/tmux/tmux.reset.conf
link "$DOTFILES/tmux/themes"          ~/.config/tmux/themes
echo "Done."

# ── Claude Code ───────────────────────────────────────────────────────
echo ""
echo "Setting up Claude Code..."
SOURCE_CLAUDE="$DOTFILES/claude"
TARGET_CLAUDE="$HOME/.claude"
mkdir -p "$TARGET_CLAUDE"

# Make hook scripts executable
if [ -d "$SOURCE_CLAUDE/hooks" ]; then
  chmod +x "$SOURCE_CLAUDE/hooks"/*.py 2>/dev/null || true
fi

# Individual files
link "$SOURCE_CLAUDE/settings.json"          "$TARGET_CLAUDE/settings.json"
link "$SOURCE_CLAUDE/CLAUDE.md"              "$TARGET_CLAUDE/CLAUDE.md"
link "$SOURCE_CLAUDE/statusline-command.sh"  "$TARGET_CLAUDE/statusline-command.sh"
if [[ -f "$SOURCE_CLAUDE/claude.json" ]]; then
  link "$SOURCE_CLAUDE/claude.json" "$HOME/.claude.json"
fi

# Directories
link "$SOURCE_CLAUDE/commands" "$TARGET_CLAUDE/commands"
link "$SOURCE_CLAUDE/hooks"    "$TARGET_CLAUDE/hooks"
link "$SOURCE_CLAUDE/skills"   "$TARGET_CLAUDE/skills"

# Install excalidraw skill dependencies
REFERENCES_DIR="$SOURCE_CLAUDE/skills/excalidraw-diagram/references"
if ! "$links_only" && [ -f "$REFERENCES_DIR/pyproject.toml" ] && command -v uv &> /dev/null; then
  echo "  Installing excalidraw skill dependencies..."
  (cd "$REFERENCES_DIR" && uv sync)
  (cd "$REFERENCES_DIR" && uv run playwright install chromium)
fi
echo "Done."

# ── IdeaVim ───────────────────────────────────────────────────────────
echo ""
echo "Setting up IdeaVim..."
link "$DOTFILES/ideavimrc" ~/.ideavimrc
echo "Done."

echo ""
echo "Installation complete. Open a new terminal to apply changes."
