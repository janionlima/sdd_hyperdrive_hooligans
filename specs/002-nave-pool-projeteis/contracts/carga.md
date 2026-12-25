# Contrato: teste de carga

## `uv run python tools/carga.py [--fps N] [--sem-tela]`

Roda `tests/load/projectile_load.tscn`: o jogo com 1.000 projéteis ativos, repostos ao sair da tela.

| Uso | Comando | Limite por quadro | Duração |
| --- | --- | --- | --- |
| Concluir a spec, no PC de referência | `tools/carga.py` | 1/120 s (padrão) | 60 s reais |
| Steam Deck, até o portão da etapa 2 | `tools/carga.py --fps 60` | 1/60 s | 60 s reais |
| Verificação automática | `tools/verificar.py carga` | 1/60 s, sem tela | 3.600 quadros |

Só passa se **todas** as condições valerem, sem contar o aquecimento (RN-002-24):

- ao menos 99% dos quadros no limite;
- ao menos 1.000 projéteis ativos em todos os quadros medidos (o teste repõe até 1.050, para cobrir os que
  saem durante o passo);
- capacidade do pool igual no início e no fim;
- nenhum erro no log, e o relatório final presente.

A saída informa mediana, p99, pior quadro, percentual no limite, processador e placa de vídeo. Códigos 0, 1 e
2 como no [contrato da spec 001](../../001-projeto-base-ci/contracts/cli.md).

## Mudanças em `tools/verificar.py`

Nova etapa `carga`, depois de `cena`, também no workflow. Ela não comprova a meta: o executor do GitHub não
tem placa de vídeo nem o hardware de referência. O limite de 1/60 s serve para acusar regressões grandes sem
falhas por oscilação do executor.
