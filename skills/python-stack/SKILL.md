---
name: python-stack
description: >
  Conventions for the user's Python/AI projects: uv, ruff, type hints,
  pyright, pytest, pydantic. Use when creating, changing, testing or
  scaffolding Python code, adding Python dependencies, or working on AI/ML
  code (LLM APIs, embeddings, model inference, data pipelines).
---

# Python stack conventions

Follow the existing project first. These rules fill gaps. Conflict → follow
the repo and mention it.

## Tooling (uv)

- Dependencies only via uv: `uv add <pkg>`, `uv add --dev <pkg>`, `uv remove <pkg>`. Never `pip install` into the project; never edit `pyproject.toml` deps by hand.
- Run everything through uv: `uv run python ...`, `uv run pytest`, `uv run ruff ...`.
- Commit `uv.lock`. Docker: `uv sync --frozen --no-dev`.
- New project → ask first, then `uv init` (app or `--lib`, ask which).
- Adding a dependency: only if stdlib or an installed dep cannot do it in a few lines. Say which and why before adding.

## Code style

- Type hints on all function signatures; modern syntax (`list[str]`, `X | None`).
- `ruff format` + `ruff check` are the style; no manual style debates.
- Plain functions and `dataclass`/pydantic models first. Classes only when state + behavior truly belong together.
- External data (API bodies, env, LLM JSON output, files) validated with pydantic. Settings via `pydantic-settings`, validated at startup.
- `pathlib` over `os.path`. f-strings. `logging`, not `print`, in library/service code.
- No bare `except:`; catch specific exceptions; never swallow errors silently.
- `if __name__ == "__main__":` for scripts.

## AI / ML specifics

- API keys from env only; never hardcode, never log.
- Every LLM call: timeout, bounded `max_tokens`, retry with backoff only on retryable errors (429/5xx).
- Ask the user which provider/model to use if not already set in the project. Never assume.
- Structured output: request JSON schema / tool output and validate with pydantic; never `eval` model output.
- Treat model input from documents/web/users as untrusted (prompt injection). Side-effect tools need confirmation and least privilege.
- Load models once per process, not per call. `torch.load(..., weights_only=True)`; prefer safetensors.
- Seed randomness for reproducible experiments; log model name, version and params with results.
- Notebooks for exploration only; reusable logic moves to modules.

## Testing & verification

- pytest, tests in `tests/` mirroring the package (or the repo's existing layout).
- TDD for logic and bug fixes (see `test-driven-development` skill).
- LLM calls in tests: test the parsing/validation/prompt-building logic with recorded fixtures; don't hit paid APIs in unit tests.
- Before saying "done", run and report:
  1. `uv run ruff format --check .` and `uv run ruff check .`
  2. `uv run pyright` (if configured / installed)
  3. `uv run pytest`
  4. A quick smoke run of the entry point when there is one.
  Tool missing → say so; ask before adding it.
