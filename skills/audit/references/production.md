# Lens 4: Production & Docker

Catches "works on my machine". Services deploy as Docker images (see the
`komodo-docker-image` skill for the user's build/deploy setup).

## Checklist

**Configuration**
- Every env var the code reads is documented in `.env.example` and validated at startup (zod / pydantic-settings) — fail fast with a clear message.
- No dev defaults silently used in prod (localhost URLs, debug flags, test keys).
- Next.js: build-time vs runtime env understood (`NEXT_PUBLIC_*` is baked in at build time).

**Failure modes** — for each external dependency (DB, LLM API, third-party API, filesystem):
- What happens when it is down, slow, or returns garbage? Timeout + clear error, no hang, no data corruption.
- Retries only for idempotent operations.
- Partial failure in multi-step writes → transaction or compensating action.

**Data & migrations**
- Drizzle schema change has a generated migration (`drizzle-kit generate`) committed; no `push` against prod.
- Migration safe on existing data (NOT NULL columns have defaults/backfill, no destructive drop without plan).
- Migration runs before new code needs it; old code survives the new schema during rollout.

**Docker**
- Multi-stage build, slim runtime image, non-root user, `.dockerignore` correct.
- Healthcheck endpoint / `HEALTHCHECK` present and cheap.
- Graceful shutdown: handles SIGTERM (close DB pool, finish in-flight requests/jobs).
- Logs to stdout/stderr, structured enough to search; no secrets/PII in logs.
- Persistent data in volumes, not the container filesystem.
- Next.js: `output: "standalone"` for small images.
- Python: `uv sync --frozen --no-dev` in image; lockfile committed.

**Operations**
- Background jobs/cron: idempotent, safe if two instances run, have a timeout.
- Observability: errors are reported somewhere the user will see them.
- Rollback: can the previous image run against the current DB?

## Output for this lens

"Lens notes → Production": Config / Failure modes / Migrations / Docker /
Operations as PASS / CONCERNS / N/A.
