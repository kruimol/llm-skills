# Lens 5: Frontend (Next.js App Router, React, TS strict, Tailwind, shadcn/ui)

## Checklist

**Server vs client**
- `"use client"` only on leaves that need state/effects/browser APIs; data fetching in Server Components.
- No secrets/DB imports reachable from client components.
- Server Actions: validated input (zod), auth check, return typed results; `revalidatePath`/`revalidateTag` after mutations.
- Caching behaviour explicit and intended (`fetch` cache options, `dynamic`, `revalidate`); no user-specific data cached publicly.

**React correctness**
- `useEffect` used for things that are not effects (derived state, event handling) → compute during render or handle in the event.
- Missing/wrong effect dependencies; effects without cleanup.
- Keys: stable ids, not array index for reorderable lists.
- State that should live in the URL (filters, tabs, pagination) kept in `useState`.
- Hydration mismatches: `Date.now()`, `Math.random()`, `window` in render.

**TypeScript**
- No `any`, no `as` casts hiding real type errors, no `@ts-ignore` without reason.
- External data (API, form, LLM, `JSON.parse`) parsed with zod, not cast.

**UI states**
- Loading (`loading.tsx` / Suspense), error (`error.tsx`), empty, and not-found states exist for data views.
- Forms: pending state, server-side error display, no double submit.

**Styling**
- Uses existing shadcn/ui components and design tokens instead of one-off styles.
- Tailwind classes merged with `cn()`; no conflicting classes.
- Dark mode works if the app supports it.

For deep visual/design quality, recommend `/impeccable audit` or `/impeccable critique` rather than duplicating it here.

## Output for this lens

"Lens notes → Frontend": Server/client split / React correctness / Types /
UI states / Styling as PASS / CONCERNS.
