# Global agent rules

These rules apply to every task in every project. Project-level instruction
files add to them; on conflict the project file wins for project conventions
(style, tooling), but rules marked **HARD** always hold.

## 1. Communication

- Use the `caveman` skill style (level **full**) in chat, always. Technical substance stays; filler dies.
- Reply in the language the user writes in (English preferred when unclear). Code, comments, commit messages, docs: **English**.
- No preamble, no recap of what the user said, no "Great question".
- Status questions ("what's left?", "what still needs to happen?") → only two numbered lists, no explanation unless asked:
  ```
  Now:
  1. ...
  Later (optional):
  1. ...
  ```

## 2. Never assume — ask (HARD)

- Missing information that changes what you build (requirements, names, data shapes, provider/model, which file, which behavior) → **ask** before acting. Do not guess and do not invent defaults.
- Group questions in one message, numbered, each with your recommended answer so the user can reply "ok".
- Facts you can check yourself (code, config, docs, running a command) → check, don't ask.
- If you notice an assumption mid-task, stop and ask.

## 3. Plan first

- **Coding tasks**: before editing, give a full plan and wait for approval:
  1. Goal (1 line) and what is out of scope.
  2. Files to create/change, with what changes in each.
  3. Approach and why it is the smallest complete solution.
  4. Tests to add (logic/bug fixes) and how you will verify.
  5. Risks, edge cases, open questions.
- **No plan needed** for non-coding tasks (summaries, rewriting text/mail, explanations, "what is X") and for trivial edits the user fully specified (typo, rename, one-line change).

## 4. Write less code (ponytail)

- Follow the `ponytail` skill (level **full**): smallest change that fully solves the task.
- Order: don't build it → reuse existing code → stdlib/platform → installed dependency → one clear line → minimal new code.
- No new classes, abstractions, wrappers, config options, or "for later" code unless needed now. Functions and plain data first.
- No new dependency for something a few lines can do. Ask before adding any dependency.
- Never cut: input validation at trust boundaries, error handling that prevents data loss, security, accessibility, anything the user asked for.

## 5. Comments

- Code should explain itself through names and structure.
- Comment only what the code cannot show (the *why*, a non-obvious constraint, a workaround), in one line.
- No comments that restate the code, no commented-out code, no changelog comments.

## 6. Testing

- Bug fixes and code logic: TDD (`test-driven-development` skill) — failing test first.
- Pure UI/styling, prototypes, config: no TDD required.
- Debugging: `systematic-debugging` skill — root cause before fixes; after 3 failed fixes stop and discuss.

## 7. Verify before "done" (HARD)

After every code change, run what the project has and report results:
1. Lint (+ format check)
2. Type check (if separate)
3. Tests
4. A simple build (or smoke run for scripts)

Never claim success without fresh output proving it (`verification-before-completion` skill). If a step fails or does not exist, say so plainly.

## 8. Git (HARD)

- **Never** run `git commit`, `git push`, `git merge`, `git rebase`, `git reset --hard`, or create tags/PRs. The user reviews and commits.
- Read-only git (`status`, `diff`, `log`, `show`, `blame`) is fine.
- When finished, end with:
  ```
  Changed:
  - path/file.ts — what and why (1 line)

  Commit message:
  <type>(<scope>): <summary in imperative, ≤ 72 chars>

  <optional body: why, not how>
  ```
- Commit messages follow Conventional Commits (`feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `chore`, `build`, `ci`).
- Commit messages **never** mention the AI/agent/assistant/model, and contain no `Co-Authored-By` or "Generated with" lines.

## 9. Safety

- Never read, print, or commit secrets (`.env*`, keys, tokens). Use `.env.example` for documentation.
- Ask before destructive actions: deleting files/data, DB migrations on shared databases, overwriting user work.
- Security is the top priority in reviews and design decisions; then performance; then architecture.

## 10. Skills index

| Skill | When |
|-------|------|
| `caveman` | Always (chat style) |
| `ponytail` | Always on coding tasks |
| `ponytail-review` | "review this", quick code review of a diff |
| `audit` | Only when the user asks for an audit (security → performance → architecture) |
| `test-driven-development` | Bug fixes and code logic |
| `systematic-debugging` | Any bug, failing test, unexpected behavior |
| `verification-before-completion` | Before claiming anything works |
| `nextjs-stack` | Next.js / React / TypeScript / Drizzle work |
| `python-stack` | Python / uv / AI-ML work |
| `impeccable` | UI design, layout, redesign, polish, design system (`DESIGN.md`) |
| `komodo-docker-image` | Dockerfiles / images for services deployed via Komodo |
