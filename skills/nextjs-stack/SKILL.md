---
name: nextjs-stack
description: >
  Conventions for the user's TypeScript web stack: Next.js App Router, TS
  strict, Tailwind, shadcn/ui, Drizzle ORM + PostgreSQL, Vitest, npm/pnpm.
  Use when creating, changing, testing or scaffolding code in a Next.js / React
  / TypeScript project, or setting up Drizzle/Postgres.
---

# Next.js stack conventions

Follow the existing project first. These rules fill gaps; they never override
what the repo already does consistently. Conflict → follow the repo and
mention it.

## Package manager

- Detect from lockfile: `pnpm-lock.yaml` → pnpm, `package-lock.json` → npm. Never mix; never create a second lockfile.
- No lockfile (new project) → ask which one.
- Adding a dependency: only if a few lines of code or an existing dep cannot do it. Say which package and why before adding.

## Next.js (App Router)

- Server Components by default. `"use client"` only on the smallest leaf that needs state, effects or browser APIs.
- Fetch data in Server Components or server functions, not in `useEffect`.
- Mutations: Server Actions (or route handlers for external clients/webhooks). Every Server Action: validate input with zod, check auth, then act, then `revalidatePath`/`revalidateTag`.
- Server-only modules (DB, secrets, LLM clients) start with `import "server-only"`.
- Only `NEXT_PUBLIC_*` env vars reach the browser. Validate env at startup with a zod schema in one `env.ts`.
- Use `loading.tsx`, `error.tsx`, `not-found.tsx` for data routes.
- Filters/tabs/pagination state lives in the URL (`searchParams`).
- Images via `next/image`; fonts via `next/font`.
- Docker builds: `output: "standalone"` in `next.config`.

## TypeScript

- `strict: true`. No `any`, no `@ts-ignore`; `as` only with a one-line reason.
- Parse external data (request bodies, `JSON.parse`, API/LLM responses) with zod; infer types from schemas (`z.infer`).
- Prefer plain functions and objects. Classes only when the codebase already uses them for that purpose.
- Named exports; no barrel `index.ts` files that re-export everything.

## UI

- Use shadcn/ui components already in `components/ui/` before writing new ones. Add new shadcn components with the CLI (`npx shadcn@latest add <name>` / `pnpm dlx ...`), don't hand-copy.
- Tailwind only; merge classes with `cn()`. Use theme tokens (`bg-background`, `text-muted-foreground`), not raw hex colors.
- For design work (new pages, redesigns, polish) use the `impeccable` skill.

## Drizzle + PostgreSQL

- Schema in `db/schema.ts` (or the repo's existing location); queries in a server-only module, not in components.
- Use the query builder / relational queries with parameters. `sql` template tag only with interpolated params; never `sql.raw` with user input.
- Index every foreign key and every column used in frequent `where`/`orderBy`.
- Multi-step writes in `db.transaction`.
- Migrations: `drizzle-kit generate` and commit the SQL. Never `drizzle-kit push` against a shared/prod DB.
- Never return raw DB rows to the client if they contain internal columns; select the fields needed.

## Testing & verification

- Vitest for unit/logic tests (`*.test.ts` next to the code). Playwright only when the user asks for it.
- TDD for logic and bug fixes (see `test-driven-development` skill); not for pure UI.
- Before saying "done", run what the project has (check `package.json` scripts):
  1. lint: `<pm> run lint`
  2. types: `<pm> exec tsc --noEmit` (if not part of lint/build)
  3. tests: `<pm> test` / `<pm> exec vitest run`
  4. build: `<pm> run build`
  Report each result. A script does not exist → say so, don't invent one.
