# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-11-27

### Changed
- **Breaking:** the whole project is now in English, including the skill
  instructions, the classification policy and the generated report.
- **Breaking:** category and priority labels are now in English
  (`Security`, `Bug/Fix`, `Feature`, `Tech debt`, ...; `P0 – Critical` ... `P3 – Low`).
- **Breaking:** the effort scale is now `S`/`M`/`L` (was `P`/`M`/`G`).
- **Breaking:** `--save` writes `TRIAGE.md` (was `TRIAGEM.md`).
- `scan.sh` and `install.sh` messages and comments are in English; matching
  logic and output format are unchanged.

## [1.0.0] - 2026-11-27

### Added
- `pendency-triage` skill for Claude Code, triaging markers
  (`TODO`, `FIXME`, `HACK`, `XXX`, `BUG`, `OPTIMIZE`, `REVIEW`, `DEPRECATED`, `NOTE`)
  and producing a prioritized report in Portuguese.
- Classification policy in `skill/references/policy.md`
  (category, priority P0–P3, effort P/M/G and quick wins).
- `skill/scripts/scan.sh` script with `--only` and `--exclude` filters.
- `install.sh` installer with copy mode and `--link` mode.
- `examples/demo-app` example project.

[2.0.0]: https://github.com/bolivarmardegan/pendency-triage/compare/v1.0.0...v2.0.0
[1.0.0]: https://github.com/bolivarmardegan/pendency-triage/releases/tag/v1.0.0
