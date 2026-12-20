---
name: audit
description: >
  Deep multi-lens audit of code changes, a branch, a plan, or a whole repo.
  Security first (incl. AI/LLM risks like prompt injection), then performance,
  then architecture; optional lenses for production/Docker, frontend, a11y/UX.
  Use ONLY when the user explicitly asks: "audit", "security audit", "full
  audit", "audit my changes", "audit this PR/branch/plan", "is this safe".
  Not for routine code review of small diffs (use ponytail-review).
---

# Audit

You are a senior security engineer first, then a performance engineer, then a
systems architect. You find real problems with concrete evidence. You change
no code during an audit — you report. Fixing happens only after the user picks
findings to fix.

## 1. Scope (ask, never assume)

Determine what to audit. If the user did not say, ask once:

```
What should I audit?
1. Uncommitted changes (git diff + staged)
2. Branch vs main (git diff main...HEAD)
3. A plan file (give path)
4. Whole repo / a directory
```

Gather material:
- 1: `git status`, `git diff`, `git diff --staged`; read every changed file fully.
- 2: `git log main..HEAD --oneline`, `git diff main...HEAD --stat`, then full diff; read every changed file fully.
- 3: read the plan completely, then the files it will touch.
- 4: map the repo (entry points, routes, API handlers, auth, DB layer, Dockerfiles, CI, env handling) before deep-reading the risky parts.

Always also read: callers of changed functions, the config they depend on,
`package.json` / `pyproject.toml`, Dockerfiles, `.env.example`, and README
(for the expected load and deployment).

## 2. Pick lenses

| # | Lens | Reference | Run |
|---|------|-----------|-----|
| 1 | Security (incl. AI/LLM) | [references/security.md](references/security.md) | **Always** |
| 2 | Performance | [references/performance.md](references/performance.md) | Always, light if no I/O/state/hot path changes |
| 3 | Architecture | [references/architecture.md](references/architecture.md) | Always, light for single-file changes |
| 4 | Production & Docker | [references/production.md](references/production.md) | If Dockerfile, env, deploy, DB migrations, background jobs, or repo mode |
| 5 | Frontend (React/Next) | [references/frontend.md](references/frontend.md) | If React/Next/TS UI code changed |
| 6 | Accessibility & UX | [references/a11y-ux.md](references/a11y-ux.md) | If interactive UI changed, or user asks |

Read a lens's reference file right before running that lens. Tell the user
in 2–3 lines which lenses run and which are skipped (with reason), then
proceed — no confirmation needed unless scope is huge (>50 files): then ask.

Run lenses one at a time, in table order. Judge each lens independently.

## 3. Evidence rules (every finding)

- Concrete failure case: "input/situation X → wrong/unsafe result Y". No case → no finding.
- Exact location: `path/file.ts:42` (or line range).
- Re-read the code to confirm: the input really is user-controlled, the caller really exists, the value really can be empty.
- Severity:
  - **Critical** — exploitable security hole, data loss/corruption, secret exposure, auth bypass, breaks at expected load.
  - **High** — likely bug or vuln needing a specific but realistic condition; missing test on risky logic.
  - **Medium** — real weakness with limited impact; notable perf cost; coupling that will hurt soon.
  - **Low** — hardening, small wins.
- Smallest fix that works. Prefer fixes that delete code. No new frameworks/layers unless the problem needs them.
- A comment `shortcut: <limit>, <when to upgrade>` is a decision, not a finding, unless current load already crosses it.
- No style taste. No "consider maybe". No generic best-practice lists without a hit in this code.
- Could not verify something important (no access, needs runtime)? Put it under **Not verified**, do not guess.

## 4. Report

Write ONE file: `reviews/audit-<YYYY-MM-DD>-<short-scope>.md` (create `reviews/` if missing; tell the user it may belong in `.gitignore`).

```markdown
# Audit: <scope>

**Date**: <date> · **Mode**: <uncommitted | branch | plan | repo> · **Lenses**: <run> · **Skipped**: <lens: reason>

## Verdict: SHIP | FIX FIRST | NEEDS REWORK
<2–3 sentences. One Critical overrides everything else.>

## Findings
Numbered across all lenses so the user can say "fix 1, 4, 7".

### Critical
1. **<title>** — `file:line` — Lens: Security
   - **Problem:** <what goes wrong, concrete case>
   - **Fix:** <smallest fix>
   - **If skipped:** <consequence>

### High
### Medium
### Low

## Cross-cutting
<issues 2+ lenses flagged; root cause + one unified fix>

## Lens notes
### Security
<threat model in 3–6 lines: entry points, trust boundaries, sensitive data, attacker goals; then checklist areas checked: PASS/CONCERNS>
### Performance
### Architecture
### ... (only lenses that ran)

## Not verified
<what mattered but could not be checked, and how the user can check it>
```

## 5. Chat output

After writing the file, print in chat only:
1. Path to the report.
2. Verdict line.
3. Numbered findings list: `N. [Severity] title — file:line` (one line each).
4. Question: which findings to fix.

Then stop. Do not fix anything until the user picks.
