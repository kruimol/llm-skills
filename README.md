# AI skills

Personal, provider-independent rules and skills for coding agents.

```
AGENTS.md          global rules (always loaded)
system-prompt.md   compact version for chat apps without skills (T3 Chat, ...)
skills/            SKILL.md skills (open Agent Skills format)
install.sh         symlinks skills + AGENTS.md into agents
THIRD_PARTY.md     sources, versions, licenses, local edits
```

## Install

Claude Code:

```bash
./install.sh
```

This links every skill into `~/.claude/skills/` and adds `@<repo>/AGENTS.md`
to `~/.claude/CLAUDE.md`. Existing non-symlink folders are skipped (move them
away first). Edits in this repo are live immediately (symlinks).

Other agents that read `SKILL.md` and `AGENTS.md` (Codex, OpenCode, Cursor,
Gemini CLI, ...): pass their skill folder and global instructions file:

```bash
./install.sh --skills-dir <agent-skills-dir> --agents-file <agent-global-AGENTS.md>
```

Check the agent's docs for those paths.

Chat apps (T3 Chat etc.): paste the block from `system-prompt.md` into the
custom instructions / persona.

Remove links:

```bash
./install.sh --uninstall
```

## Skills

| Skill | Purpose |
|-------|---------|
| caveman | Terse chat, fewer tokens |
| ponytail | Smallest complete change, no over-engineering |
| ponytail-review | Quick code review of a diff |
| audit | Deep audit on request: security → performance → architecture (+ prod, frontend, a11y) |
| test-driven-development | Failing test first, for bug fixes and logic |
| systematic-debugging | Root cause before fixes |
| verification-before-completion | No "done" without proof |
| nextjs-stack | Next.js / TS / Tailwind / shadcn / Drizzle / Postgres conventions |
| python-stack | uv / ruff / pyright / pytest / AI-ML conventions |
| impeccable | UI design, layout, polish, design systems |
| komodo-docker-image | Docker images for Komodo deploys |
| security-audit | Cloudflare's multi-agent security audit / diff review (needs Node 18+) |
