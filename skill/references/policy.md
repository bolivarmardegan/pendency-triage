# Política de classificação de pendências

Política vigente usada pela skill `pendency-triage` para classificar cada marcador encontrado. Todo item recebe **uma** categoria, **uma** prioridade e **um** esforço.

> Princípio: classifique pelo **que o código realmente faz**, não só pelo texto do comentário. Um TODO pode esconder um problema crítico e um FIXME pode ser cosmético.

## Categoria

| Categoria | Quando usar |
|---|---|
| `Segurança` | senha, criptografia, autenticação, autorização, injeção, enumeração, timing attack, segredos no código. |
| `Bug/Correção` | comportamento incorreto, cálculo errado, dados corrompidos, fuso horário, arredondamento. |
| `Performance` | complexidade, consultas repetidas, ausência de cache. |
| `Funcionalidade` | recurso pendente ou incompleto. |
| `Débito técnico` | refatoração, acoplamento, código duplicado, valores fixos no código. |
| `Infra/Config` | variáveis de ambiente, persistência, deploy, observabilidade, logs. |

## Prioridade

| Prioridade | Critério |
|---|---|
| `P0 – Crítico` | falha de segurança explorável, perda ou corrupção de dados, erro financeiro. |
| `P1 – Alto` | bug que afeta usuários ou dinheiro, ou risco de produção (ex.: estado só em memória). |
| `P2 – Médio` | funcionalidade importante faltando, performance que vai degradar com escala. |
| `P3 – Baixo` | melhorias, refatorações, itens "nice to have". |

## Esforço

| Esforço | Significado |
|---|---|
| `P` | horas. |
| `M` | 1–3 dias. |
| `G` | mais que isso, ou depende de outra decisão. |

## Derivados usados no relatório

- **Quick wins**: itens com prioridade `P0`–`P2` **e** esforço `P`.
