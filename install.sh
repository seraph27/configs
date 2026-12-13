#!/bin/bash
set -e
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

mkdir -p "$HOME/.config/ai-instructions" "$HOME/.claude/hooks" "$HOME/.local/bin"

# Core dotfiles
ln -sfn "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
ln -sfn "$DOTFILES/zsh/.zprofile" "$HOME/.zprofile"
ln -sfn "$DOTFILES/git/.gitconfig" "$HOME/.gitconfig"
ln -sfn "$DOTFILES/nvim" "$HOME/.config/nvim"
ln -sfn "$DOTFILES/tmux/tmux.conf" "$HOME/.tmux.conf"

# Shared AI agent instructions (Claude Code + Codex)
ln -sfn "$DOTFILES/ai/GLOBAL.md" "$HOME/.config/ai-instructions/GLOBAL.md"
ln -sfn "$HOME/.config/ai-instructions/GLOBAL.md" "$HOME/.claude/CLAUDE.md"
ln -sfn "$HOME/.config/ai-instructions/GLOBAL.md" "$HOME/.codex/AGENTS.md"

# Claude Code hooks & status line
ln -sfn "$DOTFILES/claude/statusline-command.sh" "$HOME/.claude/statusline-command.sh"
ln -sfn "$DOTFILES/claude/hooks/guard-bash-global.sh" "$HOME/.claude/hooks/guard-bash-global.sh"
ln -sfn "$DOTFILES/claude/hooks/label-session.sh" "$HOME/.claude/hooks/label-session.sh"
if [ ! -f "$HOME/.claude/settings.json" ]; then
  cp "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json"
fi

# Convenience sync command
ln -sfn "$DOTFILES/sync.sh" "$HOME/.local/bin/sync-dotfiles"

echo "Dotfiles installed from $DOTFILES"
