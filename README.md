# pendency-triage

A Claude Code skill that triages pending-work marker comments
(`TODO`, `FIXME`, `HACK`, `XXX`, `BUG`, `OPTIMIZE`, `REVIEW`, `DEPRECATED`, `NOTE`)
in any project. Each item is classified by **category**, **priority** (P0–P3)
and **effort** (S/M/L), based on the code around the comment and not just its text.
The result is a prioritized report.

The skill is read-only: it never changes code or removes markers.

## Structure

```
pendency-triage/
├── skill/                 # what gets installed into ~/.claude/skills/pendency-triage
│   ├── SKILL.md           # skill workflow and report format
│   ├── references/
│   │   └── policy.md      # classification policy (category, priority, effort)
│   └── scripts/scan.sh    # marker scan (grep), output file:line:text
├── examples/demo-app/     # small project with markers for testing
└── install.sh             # installs the skill into Claude Code
```

## Install

```bash
./install.sh          # copy skill/ to ~/.claude/skills/pendency-triage
./install.sh --link   # or create a symlink, so edits here take effect immediately
```

If an installation already exists, it is moved to a `.bak.<timestamp>` backup first.

## Usage (in Claude Code)

```
/pendency-triage [project-path] [--only TODO,FIXME] [--exclude dir1,dir2] [--save]
```

- no path: uses the current directory
- `--only`: restricts the marker types
- `--exclude`: extra directories to ignore (common ones such as `node_modules` and `.git` are already ignored)
- `--save`: writes the report to `<project>/TRIAGE.md`

## Classification policy

The criteria live in [`skill/references/policy.md`](skill/references/policy.md),
which the skill reads right before classifying. Edit that file to adapt the
categories, priority levels or effort scale to your team.

## Run the scan only

```bash
bash skill/scripts/scan.sh examples/demo-app
bash skill/scripts/scan.sh ~/other-project --only FIXME,BUG
```

The list goes to stdout and the summary with counts goes to stderr.
