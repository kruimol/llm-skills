# Lens 6: Accessibility & UX (only when interactive UI changed, or on request)

## Accessibility

- Every interactive element is reachable and operable by keyboard; visible focus ring.
- Native elements first (`<button>`, `<a href>`, `<label>`); no clickable `<div>`.
- Icon-only buttons have an accessible name (`aria-label`).
- Form inputs have labels; errors are linked (`aria-describedby`) and announced.
- Dialogs/menus trap focus, close on Escape, return focus to the trigger (shadcn/Radix does this — check it was not broken).
- Color contrast ≥ 4.5:1 for text; information not conveyed by color alone.
- Images have meaningful `alt` (or `alt=""` if decorative).
- Motion respects `prefers-reduced-motion`.
- Dynamic content updates (toasts, streaming AI output) use a live region where needed.

## UX

- Every action gives feedback (pending, success, error).
- Error messages say what happened and what to do next.
- Destructive actions need confirmation or undo.
- Empty states explain what to do.
- Nothing jumps around while loading (layout shift).
- Works on mobile widths; touch targets ≥ 40px.

For full design critique use `/impeccable critique` / `/impeccable audit`.

## Output for this lens

"Lens notes → A11y & UX": Keyboard / Semantics / Forms / Contrast / Motion /
Feedback / Errors as PASS / CONCERNS.
