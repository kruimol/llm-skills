# Third-party skills

Vendored copies. Local edits are listed; update by re-copying from upstream
and re-applying the edits.

| Skill | Source | Version / commit | License | Local edits |
|-------|--------|------------------|---------|-------------|
| `caveman` | github.com/JuliusBrussee/caveman (`skills/caveman`) | 2.7.0 (`2fd153c`) | MIT (`licenses/caveman-MIT.txt`) | none |
| `ponytail` | github.com/DietrichGebert/ponytail (`skills/ponytail`) | `c018488` | MIT (`licenses/ponytail-MIT.txt`) | none |
| `ponytail-review` | github.com/DietrichGebert/ponytail (`skills/ponytail-review`) | `c018488` | MIT | none |
| `test-driven-development` | github.com/obra/superpowers | `522986d` | MIT (`licenses/superpowers-MIT.txt`) | scope limited to bug fixes + code logic (description + "When to Use") |
| `systematic-debugging` | github.com/obra/superpowers | `522986d` | MIT | removed `superpowers:` skill prefixes |
| `verification-before-completion` | github.com/obra/superpowers | `522986d` | MIT | none |
| `impeccable` | github.com/pbakaus/impeccable (plugin `skills/impeccable`) | 4.11.1 (`2fc5e14`) | Apache 2.0 (declared in SKILL.md frontmatter) | none |
| `security-audit` | github.com/cloudflare/security-audit-skill (`skills/security-audit`) | `ff8913c` | MIT (`licenses/security-audit-MIT.txt`) | none |

Own skills: `audit` (lens structure inspired by the audit-suite plugin),
`nextjs-stack`, `python-stack`, `komodo-docker-image`.

Note: `impeccable` works standalone; its optional helper subagents only exist
when installed as the Claude Code plugin (it falls back to `reference/degraded/`).
