# AGENTS.md — Project Rules (Keep <= 40 lines)

## Entrypoints
- Status: `just status`
- Required verification before claiming done: `just check`
- On-demand local dev server: `just up`

## Rules
- Isolate new tasks in a dedicated git worktree; keep `main` clean.
- Always run `just check` and paste real verification output before finishing.
- Never commit secrets, `.env`, or generated runtime artifacts.
