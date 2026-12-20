# Lens 3: Architecture

You see dependency arrows, boundaries and coupling — not code style. The goal:
the change must not make the system harder to understand or change.
Over-engineering is a finding just like spaghetti.

## Process

1. Sketch the dependency graph of touched modules (who imports whom).
2. Map layers: e.g. Next.js `app/` (routes, Server Components/Actions) → `lib/` or `server/` (domain logic) → `db/` (Drizzle schema + queries) → external services. Python: entry (CLI/API) → service/domain → adapters (DB, LLM, files).
3. Find every boundary crossing in the change; check each is clean.
4. Ask: if requirement X changes, how many files change? Is that reasonable?

## Checklist

**Too much structure (ponytail violations)**
- Abstraction/interface/base class with exactly one implementation.
- Factory/registry/plugin system with one entry.
- Config options nobody sets; generic "utils" for one call site.
- Wrapper functions that only forward arguments.
- New class where a function or plain object does the job.
- New dependency where stdlib/platform/existing helper does it.

**Too little structure**
- Same logic copy-pasted 3+ times that must change together.
- One function/file doing several unrelated jobs (split by job, never by line count).
- Business logic inside route handlers/components that other entry points also need.

**Boundaries**
- Client components importing server-only code (DB, secrets). Server-only modules should `import "server-only"`.
- DB access scattered across components instead of a query layer.
- Circular imports (also via types).
- Lower layer importing a higher one (db → app).
- Leaky types: DB row types passed straight to the client, exposing internal columns.

**Data flow & state**
- Can you trace data from source to sink without confusion?
- Duplicate sources of truth (same state in DB and client store and URL).
- Shared mutable module-level state in server code (breaks with multiple instances).

**Change propagation**
- Changed function signature/behavior: all callers updated?
- Public API/DB schema change: migration present, backwards compatible during deploy?

## Output for this lens

"Lens notes → Architecture": a short dependency sketch (ASCII ok) of what
the change touches, boundary crossings (clean / not), then
Over-engineering / Duplication / Boundaries / Data flow / Change propagation
as PASS / CONCERNS.
