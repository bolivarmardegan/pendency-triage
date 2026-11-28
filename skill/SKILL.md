---
name: pendency-triage
description: Triages pending-work markers (TODO, FIXME, HACK, XXX, BUG, OPTIMIZE, REVIEW, DEPRECATED, NOTE) in any project the user chooses, classifying each item by category, priority and effort and producing a prioritized report. Use when the user asks to triage, survey or prioritize TODOs, FIXMEs, pending items, tech debt or marker comments in a project or folder.
argument-hint: "[project-path] [--only TODO,FIXME] [--exclude dir1,dir2] [--save]"
allowed-tools: Bash(bash ~/.claude/skills/pendency-triage/scripts/scan.sh:*), Read, Grep, Glob
---

# Pending-item triage (TODO / FIXME / ...)

You will triage the pending-work markers of a project. **This skill is read-only**: do not change code or remove markers. The only write allowed is the report file, and only when the user asks for it (`--save`).

Arguments received: `$ARGUMENTS`

## 1. Resolve the target

- If `$ARGUMENTS` contains a path, use it as the target project (expand `~`). Otherwise, use the current working directory.
- If the path does not exist, tell the user and stop.
- Pass the `--only` and `--exclude` options to the script, if present. `--save` is handled only by you (step 5).

## 2. Scan

Run:

```bash
bash ~/.claude/skills/pendency-triage/scripts/scan.sh <path> [--only ...] [--exclude ...]
```

The output has one line per marker in the format `file:line:text`, with paths relative to the project. The count summary goes to stderr.

- If there are no markers, say so and stop.
- If there are **more than ~150 markers**, report the total and ask whether the user wants to narrow it down by directory or type. If they want everything, analyze FIXME/BUG/HACK/XXX with full context and classify the rest in bulk from their text.

## 3. Read the context

For each marker, read the surrounding code (about 10 lines before and after, or the whole function when it is short). Group reads by file so you do not read the same file more than once. Classify by **what the code actually does**, not just by the comment text. A TODO can hide a critical problem and a FIXME can be cosmetic.

If the project is a git repository, you may use `git -C <path> blame -L <line>,<line> <file>` to find out how old the most important items are. This is optional; use it only when it helps prioritize.

## 4. Classify

**Before classifying, read the current policy** with the Read tool:

```
~/.claude/skills/pendency-triage/references/policy.md
```

That file is the single source of truth for the **Category**, **Priority** (`P0`–`P3`) and **Effort** (`S`/`M`/`L`) criteria. For each item, assign exactly one value on each axis, using only the values defined there. Do not invent categories or levels. If the policy changes, the file wins.

## 5. Report

Reply in **English**, in this format:

```markdown
# Pending-item triage — <project name>

**Target:** <absolute path> · **Date:** <date> · **Total:** N markers (X TODO, Y FIXME, ...)

## Summary
| Priority | Count |   | Category | Count |
|---|---|---|---|---|
...

<2–4 sentences with the overall picture: where the biggest risk is and what to tackle first.>

## P0 – Critical
| # | Location | Marker | Category | Effort | Why it matters | Next step |
|---|---|---|---|---|---|---|
| 1 | `src/auth.js:32` | FIXME: sha256 ... | Security | M | ... | ... |

## P1 – High
...
## P2 – Medium
...
## P3 – Low
...

## Quick wins
<items that meet the quick-win definition in references/policy.md>

## Suggested groupings
<themes that can become a single task/PR, e.g. "Move in-memory persistence to a database (3 items)">
```

Report rules:
- Use `file:line` exactly as the script returned it.
- In the "Why it matters" column, give a concrete justification based on the code you read, not generalities.
- In "Next step", give an objective action (e.g. "replace with `crypto.timingSafeEqual`").
- Omit empty priority sections.
- Do not invent markers the script did not find.

If the user passed `--save`, write the report to `<project-path>/TRIAGE.md` and tell them the path. If the file already exists, ask before overwriting it. Without `--save`, present the report in the chat only and offer to save it in one line at the end.
