# Guard for Cursor agent terminal
if [[ -n "$CURSOR_AGENT" ]]; then
  return 0 2>/dev/null || exit 0
fi
# For clangd to find bits/stdc++.h
export CPLUS_INCLUDE_PATH="$HOME/Documents/GitHub/competitve-programming/include:$CPLUS_INCLUDE_PATH"
eval "$(zoxide init zsh)"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Add Cargo (Rust) to PATH
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
alias tsfix='find ~/.local/share/nvim -name "*.so" -exec codesign -f -s - {} \; && find /opt/homebrew/Cellar/neovim -name "*.so" -exec codesign -f -s - {} \;'

# Claude Code flags
export CLAUDE_CODE_DISABLE_AUTO_MEMORY=1
# these two capped every session at 200K instead of Opus 5's 1M, removed 2026-08-13
# export CLAUDE_CODE_DISABLE_1M_CONTEXT=1
# export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<

# Claude Code per-repo agent view (wb = WhiteBox, lb = LunaBill)
_claude_agents_current() {
  local claude_bin="$HOME/.local/bin/claude"
  local command_line
  local current_path
  local current_version
  local daemon_status
  local pid
  local stale_pids

  hash -r
  if [[ ! -x "$claude_bin" ]]; then
    print -u2 "claude not found at $claude_bin"
    return 127
  fi

  local newest_version
  newest_version="$(find "$HOME/.local/share/claude/versions" -maxdepth 1 -type f -perm -111 -print 2>/dev/null | sed 's#.*/##' | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)"
  if [[ -n "$newest_version" && "$claude_bin" != "$HOME/.local/share/claude/versions/$newest_version" ]]; then
    ln -sfn "$HOME/.local/share/claude/versions/$newest_version" "$claude_bin"
    hash -r
  fi

  current_version="$("$claude_bin" --version 2>/dev/null | awk '{print $1}')"
  current_path="$HOME/.local/share/claude/versions/$current_version"
  stale_pids=()
  if [[ -n "$current_version" ]]; then
    while IFS= read -r pid; do
      [[ -z "$pid" ]] && continue
      command_line="$(ps -p "$pid" -o command= 2>/dev/null)"
      if [[ "$command_line" == *"$HOME/.local/share/claude/versions/"* && "$command_line" != *"$current_path"* ]]; then
        stale_pids+=("$pid")
      fi
    done < <(pgrep -f "$HOME/.local/share/claude/versions/" 2>/dev/null)
  fi
  if (( ${#stale_pids[@]} > 0 )); then
    print -u2 "Stopping stale Claude worker version before launch..."
    kill -TERM "${stale_pids[@]}" 2>/dev/null || true
    sleep 1
    kill -KILL "${stale_pids[@]}" 2>/dev/null || true
  fi

  daemon_status="$("$claude_bin" daemon status 2>&1 || true)"
  if [[ "$daemon_status" == *"different CLI version"* || "$daemon_status" == *"warning: running daemon is"* ]]; then
    print -u2 "Stopping stale Claude daemon before launch..."
    "$claude_bin" daemon stop --any >/dev/null 2>&1 || true
  fi

  "$claude_bin" "$@"
}

wb() { cd "$HOME/Documents/GitHub/whitebox" && _claude_agents_current agents --cwd "$HOME/Documents/GitHub/whitebox" "$@"; }
lb() { cd "$HOME/Documents/GitHub/LunaBill" && _claude_agents_current agents --cwd "$HOME/Documents/GitHub/LunaBill" "$@"; }

# Turso
export PATH="$PATH:$HOME/.turso"


# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# Added by Devin
export PATH="$HOME/.codeium/windsurf/bin:$PATH"

# Machine-specific secrets & overrides (never committed)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
