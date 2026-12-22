# Roteiro de validação

Comandos e códigos de saída em [contracts/cli.md](./contracts/cli.md). A implementação ainda não existe;
este roteiro vale depois dela.

## Pré-requisitos

- Git e [`uv`](https://docs.astral.sh/uv/)
- Godot 4.7.2-stable, no `PATH` como `godot` ou indicado por `GODOT_BIN`. No Windows, use o executável
  `_console.exe`, que mostra a saída no terminal.

## Preparar um clone

```text
git clone https://github.com/janionlima/sdd_hyperdrive_hooligans.git
cd sdd_hyperdrive_hooligans
git config core.hooksPath .githooks
uv run python tools/verificar.py
```

**Esperado**: quatro etapas `OK`, em menos de 10 minutos desde o clone (CS-001-01).

## Cenários

| # | Ação | Esperado |
| --- | --- | --- |
| 1 | Abrir o projeto no Godot e rodar | Cena inicial, sem erros (RN-001-01) |
| 2 | Trocar `raridade` por `raridde` em `hyperdrive_cell.json` e rodar a etapa `dados` | Falha com dois problemas: campo desconhecido e campo ausente (RN-001-04, 09, 22) |
| 3 | Commitar o erro do cenário 2, corrigir sem commit e tentar o push | Push impedido; correção intacta (RN-001-20) |
| 4 | Em um branch, enviar o erro com `git push --no-verify` e abrir um pull request | `verificacao` falha no passo `dados`; merge bloqueado (RN-001-16 a 18) |
| 5 | Corrigir e enviar no mesmo branch | `verificacao` passa; merge liberado |
| 6 | Commitar algo válido na `main` e rodar `git push origin main` | Recusado: ainda não há verificação (RN-001-18) |
| 7 | Enviar o mesmo commit pelo fluxo de [contracts/ci.md](./contracts/ci.md#enviar-um-commit-para-a-main) | Aceito depois de `verificacao` passar |
| 8 | Alterar um valor de referência do gerador e rodar a etapa `testes` | Falha em `seeded_rng_test.gd` (RN-001-23) |
| 9 | Rodar todas as etapas dez vezes no mesmo commit | Dez resultados iguais (CS-001-04) |

Ao final, desfaça as alterações dos cenários 2, 3 e 8 e apague o branch do cenário 4.

## Conferir o bloqueio no GitHub

```text
uv run pytest tools/tests -m remoto
```

**Esperado**: a regra que exige `verificacao` está ativa na `main`.
