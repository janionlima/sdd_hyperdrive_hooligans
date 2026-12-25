# Contrato: linha de comando

Todos os comandos rodam na raiz do repositório.

## `uv run python tools/verificar.py [etapa]`

| Etapa | O que faz | Regras |
| --- | --- | --- |
| `ferramentas` | Testes das ferramentas, sem os marcados `remoto` | RN-001-01 a 13, 16 a 22, 24, 25 |
| `dados` | Valida `data/` | RN-001-03 a 10, 22, 25 |
| `testes` | Testes do jogo, sem editor nem tela | RN-001-01, 11 a 15, 23 |
| `cena` | Roda a cena inicial e procura erros no log | RN-001-01 |
| `carga` | Teste de carga sem tela, contra regressões; ver [carga.md](../../002-nave-pool-projeteis/contracts/carga.md) | RN-002-24 |
| (nenhuma) | Todas, na ordem acima, mesmo que uma falhe | RN-001-19 |

| Código | Significado |
| --- | --- |
| 0 | Tudo passou |
| 1 | Ao menos uma verificação falhou |
| 2 | Não foi possível verificar: falta o Godot, versão errada ou uso incorreto |

- `GODOT_BIN` indica o executável do Godot; sem ela, procura `godot` no `PATH`. Só a etapa `dados`
  dispensa o Godot.
- Sem o Godot certo, as etapas que precisam dele aparecem como `FALHOU`, com o motivo, e as demais rodam.
- Se uma etapa falha e outra não pode rodar, o código é 2.
- O resumo final traz uma linha por etapa, com `OK` ou `FALHOU`.
- Saída em UTF-8, inclusive no Windows.

## `uv run python tools/validar_dados.py [--raiz PASTA]`

Valida `PASTA/data` (padrão: raiz do repositório). Uma linha por problema, no formato
`arquivo: campo: motivo`, e ao final o total de arquivos conferidos e de problemas. Códigos 0, 1 e 2 como
acima.

## `git config core.hooksPath .githooks`

Ativa a verificação local, uma vez por clone (RN-001-21). Para pular de propósito: `git push --no-verify`.
