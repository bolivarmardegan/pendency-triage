# Changelog

Todas as mudanças relevantes deste projeto são registradas aqui.
O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/)
e o projeto usa [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [1.0.0] - 2026-11-27

### Adicionado
- Skill `pendency-triage` para o Claude Code, com triagem de marcadores
  (`TODO`, `FIXME`, `HACK`, `XXX`, `BUG`, `OPTIMIZE`, `REVIEW`, `DEPRECATED`, `NOTE`)
  e relatório priorizado em português.
- Política de classificação em `skill/references/policy.md`
  (categoria, prioridade P0–P3, esforço P/M/G e quick wins).
- Script `skill/scripts/scan.sh` com filtros `--only` e `--exclude`.
- Instalador `install.sh` com modo cópia e modo `--link`.
- Projeto de exemplo `examples/demo-app`.

[1.0.0]: https://github.com/bolivarmardegan/pendency-triage/releases/tag/v1.0.0
