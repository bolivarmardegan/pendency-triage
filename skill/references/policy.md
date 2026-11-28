# Pending-item classification policy

Current policy used by the `pendency-triage` skill to classify every marker it finds. Each item gets **one** category, **one** priority and **one** effort.

> Principle: classify by **what the code actually does**, not just by the comment text. A TODO can hide a critical problem and a FIXME can be cosmetic.

## Category

| Category | When to use |
|---|---|
| `Security` | passwords, cryptography, authentication, authorization, injection, enumeration, timing attacks, secrets in code. |
| `Bug/Fix` | incorrect behavior, wrong calculations, corrupted data, time zones, rounding. |
| `Performance` | complexity, repeated queries, missing cache. |
| `Feature` | pending or incomplete functionality. |
| `Tech debt` | refactoring, coupling, duplicated code, hard-coded values. |
| `Infra/Config` | environment variables, persistence, deployment, observability, logging. |

## Priority

| Priority | Criteria |
|---|---|
| `P0 – Critical` | exploitable security flaw, data loss or corruption, financial error. |
| `P1 – High` | bug that affects users or money, or a production risk (e.g. in-memory-only state). |
| `P2 – Medium` | important missing feature, performance that will degrade at scale. |
| `P3 – Low` | improvements, refactorings, "nice to have" items. |

## Effort

| Effort | Meaning |
|---|---|
| `S` | hours. |
| `M` | 1–3 days. |
| `L` | more than that, or depends on another decision. |

## Derived values used in the report

- **Quick wins**: items with priority `P0`–`P2` **and** effort `S`.
