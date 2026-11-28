# pendency-triage

Skill do Claude Code que faz a triagem dos comentários marcadores de pendência
(`TODO`, `FIXME`, `HACK`, `XXX`, `BUG`, `OPTIMIZE`, `REVIEW`, `DEPRECATED`, `NOTE`)
em qualquer projeto. Cada item é classificado por **categoria**, **prioridade** (P0–P3)
e **esforço** (P/M/G), com base no código ao redor do comentário e não só no texto dele.
O resultado é um relatório priorizado em português.

A skill é somente leitura: não altera código nem remove marcadores.

## Estrutura

```
pendency-triage/
├── skill/                 # o que é instalado em ~/.claude/skills/pendency-triage
│   ├── SKILL.md           # fluxo da skill e formato do relatório
│   ├── references/
│   │   └── policy.md      # política de classificação (categoria, prioridade, esforço)
│   └── scripts/scan.sh    # varredura dos marcadores (grep), saída arquivo:linha:texto
├── examples/demo-app/     # projeto pequeno com marcadores para testar
└── install.sh             # instala a skill no Claude Code
```

## Instalar

```bash
./install.sh          # copia skill/ para ~/.claude/skills/pendency-triage
./install.sh --link   # ou cria um link simbólico, para editar aqui e valer na hora
```

Se já houver uma instalação, ela é movida para um backup `.bak.<data>` antes.

## Usar (no Claude Code)

```
/pendency-triage [caminho-do-projeto] [--only TODO,FIXME] [--exclude dir1,dir2] [--save]
```

- sem caminho: usa o diretório atual
- `--only`: restringe os tipos de marcador
- `--exclude`: diretórios extras a ignorar (os comuns, como `node_modules` e `.git`, já são ignorados)
- `--save`: grava o relatório em `<projeto>/TRIAGEM.md`

## Rodar só a varredura

```bash
bash skill/scripts/scan.sh examples/demo-app
bash skill/scripts/scan.sh ~/outro-projeto --only FIXME,BUG
```

A lista sai em stdout e o resumo com contagens em stderr.
