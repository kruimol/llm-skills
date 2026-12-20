# Lens 2: Performance

Judge against the expected load (find it in README/deploy config; state the
load you assumed). Fine for one user ≠ fine for many.

## Process

1. Identify the hot paths: per request, per keystroke/render, per item in a loop, per token in a stream, per job run.
2. Count I/O on each hot path: DB queries, HTTP/LLM calls, file reads.
3. Look for things that grow and never shrink.

## Checklist

**Database (Drizzle / Postgres)**
- N+1: a query inside a loop or per list item → use a join, `inArray`, or Drizzle relational query `with`.
- Missing index on columns used in `where`, `orderBy`, joins, foreign keys. Check the schema file.
- Unbounded `select()` without `limit` on user-facing lists → pagination.
- Selecting all columns incl. large blobs/JSON when a few fields are needed.
- Multiple dependent writes without a transaction (also a correctness issue).
- Connection handling: one pool per process, not per request; serverless/edge uses a suitable driver.

**Network / async**
- Independent awaits in sequence → `Promise.all` / `asyncio.gather`.
- Request waterfalls in Next.js: parent awaits before child fetches can start; fetch in parallel or stream with `Suspense`.
- No timeout on outbound HTTP/LLM calls.
- Polling where a webhook/event exists.
- Retries without backoff/jitter.

**LLM / AI**
- Same prompt computed repeatedly without caching (prompt caching, result cache).
- Streaming responses buffered fully before sending.
- Embeddings recomputed for unchanged content.
- Huge context stuffed into every call when retrieval would do.
- Model loaded per request instead of once per process (Python).
- Sync/blocking inference inside an async server event loop → run in a worker/thread pool.

**Memory / growth**
- In-memory caches/maps/lists with no eviction or size limit.
- Event listeners / intervals / subscriptions without cleanup.
- Reading whole large files when streaming would do.

**Frontend (Next.js)**
- `"use client"` higher in the tree than needed → bigger bundle.
- Heavy libs imported at top level that could be `next/dynamic` / lazy.
- Barrel imports pulling whole libraries.
- Images without `next/image` / sizes; layout shift.
- Unnecessary re-renders from new object/array/function props on every render in hot components.
- Data fetched client-side that could be fetched in a Server Component.

**Python**
- Pandas/numpy: Python loops over rows → vectorize.
- O(n²) membership checks on lists → set/dict.
- Repeated regex compilation inside loops.

## Severity guide

- Breaks or times out at expected load → Critical/High.
- Measurable slowness users notice (>100ms per interaction, >1s page) → Medium.
- Micro-wins → Low (only if in a hot loop).

## Output for this lens

"Lens notes → Performance": assumed load, hot paths found, then
DB / Network / LLM / Memory / Frontend as PASS / CONCERNS / N/A.
