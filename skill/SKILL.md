---
name: pendency-triage
description: Faz a triagem de marcadores de pendência (TODO, FIXME, HACK, XXX, BUG, OPTIMIZE, REVIEW, DEPRECATED, NOTE) em qualquer projeto escolhido pelo usuário, classificando cada item por categoria, prioridade e esforço e gerando um relatório priorizado. Use quando o usuário pedir triagem/levantamento/priorização de TODOs, FIXMEs, pendências, débito técnico ou comentários marcadores em um projeto ou pasta.
argument-hint: "[caminho-do-projeto] [--only TODO,FIXME] [--exclude dir1,dir2] [--save]"
allowed-tools: Bash(bash ~/.claude/skills/pendency-triage/scripts/scan.sh:*), Read, Grep, Glob
---

# Triagem de pendências (TODO / FIXME / ...)

Você vai fazer a triagem dos marcadores de pendência de um projeto. **Esta skill é somente leitura**: não altere código nem remova marcadores. A única escrita permitida é o arquivo de relatório, e só quando o usuário pedir (`--save`).

Argumentos recebidos: `$ARGUMENTS`

## 1. Definir o alvo

- Se `$ARGUMENTS` tiver um caminho, use-o como projeto alvo (expanda `~`). Se não tiver, use o diretório de trabalho atual.
- Se o caminho não existir, avise o usuário e pare.
- Repasse ao script as opções `--only` e `--exclude`, se existirem. `--save` é tratado só por você (passo 5).

## 2. Varrer

Execute:

```bash
bash ~/.claude/skills/pendency-triage/scripts/scan.sh <caminho> [--only ...] [--exclude ...]
```

A saída tem uma linha por marcador no formato `arquivo:linha:texto`, com caminhos relativos ao projeto. O resumo de contagem vem em stderr.

- Se não houver marcadores, informe isso e encerre.
- Se houver **mais de ~150 marcadores**, informe o total e pergunte se o usuário quer restringir por diretório ou tipo. Se ele quiser tudo, analise os FIXME/BUG/HACK/XXX com contexto completo e classifique os demais em lote pelo texto.

## 3. Ler o contexto

Para cada marcador, leia o código ao redor (cerca de 10 linhas antes e depois, ou a função inteira quando for curta). Agrupe as leituras por arquivo para não ler o mesmo arquivo várias vezes. Classifique pelo **que o código realmente faz**, não só pelo texto do comentário. Um TODO pode esconder um problema crítico e um FIXME pode ser cosmético.

Se o projeto for um repositório git, você pode usar `git -C <caminho> blame -L <linha>,<linha> <arquivo>` para descobrir a idade dos itens mais importantes. É opcional; use só quando ajudar a priorizar.

## 4. Classificar

**Antes de classificar, leia a política vigente** com a ferramenta Read:

```
~/.claude/skills/pendency-triage/references/policy.md
```

Esse arquivo é a fonte única dos critérios de **Categoria**, **Prioridade** (`P0`–`P3`) e **Esforço** (`P`/`M`/`G`). Para cada item, atribua exatamente um valor de cada eixo usando só os valores definidos ali. Não invente categorias nem níveis. Se a política mudar, vale o que estiver no arquivo.

## 5. Relatório

Responda em **português**, neste formato:

```markdown
# Triagem de pendências — <nome do projeto>

**Alvo:** <caminho absoluto> · **Data:** <data> · **Total:** N marcadores (X TODO, Y FIXME, ...)

## Resumo
| Prioridade | Qtd |   | Categoria | Qtd |
|---|---|---|---|---|
...

<2–4 frases com a leitura geral: onde está o maior risco e o que atacar primeiro.>

## P0 – Crítico
| # | Local | Marcador | Categoria | Esforço | Por que importa | Próximo passo |
|---|---|---|---|---|---|---|
| 1 | `src/auth.js:32` | FIXME: sha256 ... | Segurança | M | ... | ... |

## P1 – Alto
...
## P2 – Médio
...
## P3 – Baixo
...

## Quick wins
<itens que atendem à definição de quick win em references/policy.md>

## Agrupamentos sugeridos
<temas que podem virar uma única tarefa/PR, ex.: "Migrar persistência em memória para banco (3 itens)">
```

Regras do relatório:
- Use `arquivo:linha` exatamente como o script retornou.
- Na coluna "Por que importa", dê uma justificativa concreta baseada no código lido, sem generalidades.
- Em "Próximo passo", indique uma ação objetiva (ex.: "trocar por `crypto.timingSafeEqual`").
- Omita seções de prioridade vazias.
- Não invente marcadores que o script não encontrou.

Se o usuário passou `--save`, grave o relatório em `<caminho-do-projeto>/TRIAGEM.md` e informe o caminho. Se o arquivo já existir, pergunte antes de sobrescrever. Sem `--save`, apresente o relatório só no chat e ofereça salvá-lo em uma linha no final.
