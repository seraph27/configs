# Shared Agent Instructions

For Codex and Claude across repositories. Priority: current task > repository instructions > this file.

## Workflow
- In owner repos, take the recommended engineering option and report it instead of blocking; ask only when a request is genuinely ambiguous.
- Isolate concurrent work: one writer per file area, separate worktrees for parallel builds. Codex: spawn subagents for substantial independent tracks.
- Start long commands with a plain comment naming the task so the UI labels them cleanly.
- Record open requests in `docs/owner-backlog.md` and corrections in the same turn (prefer a type, lint, test or hook via `correct`).
- When a tradeoff depends on owner preferences, check `~/.claude/OPINIONS.md`.

## Git & PRs
- Conventional Commits (`type(scope): verb + change`). Use a dedicated branch and worktree unless the repo requires the main checkout. Preserve unrelated changes.
- Never push a protected branch, merge, deploy, publish or run `--no-verify` unless authorized by the task or repo instructions.
- One PR per goal. Before `gh pr create`, show the annotated visual diff (or failing-then-passing test output) in chat.
- At handoff, report branch, commit, push/PR state and any dirty worktrees.

## Writing & UI
- For finished prose people read, run the `declauding` skill (`AI-TELLS.md` / `declaude_lint.py`). Do not run `declaude_review.py` or `declaude_rank.py` without approval.
- For UI work, visible changes, and fixed-size images, use the `ui`, `visual-diff`, and `visual-cards` skills. Never include PHI, customer records or secrets in shared images. Send visual options as images in chat; use `design-board` only when asked.
- Use Aside for browser work via the `aside-browser` skill.

## Machine Defaults
- Python: `uv` (`uv run` / `uvx` / `uv add`), never `pip`.
- Specs go in gitignored `specs/`. If a worktree lacks gitignored `CLAUDE.md`/`AGENTS.md`, read it from the main checkout.
- User skills live in `~/.agents/skills`, linked into `~/.claude/skills`; never double-link into `~/.codex/skills`.
- Keep `~/Desktop` empty. Resume `.tex` sources live in `~/Documents/GitHub/grad/private/resume/` (previews in `_AI_Previews/`); approved PDF goes to `~/Documents/important documents/05 Career & Employment/Resumes/CURRENT/Rex_Chao_Resume.pdf`.
