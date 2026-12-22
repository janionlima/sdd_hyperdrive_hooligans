# Modelo de Dados: Projeto base e integração contínua

## Colecionável (`data/collectibles/<id>.json`)

Schema: `data/schemas/collectible.json`. Forma tirada do "Modelo de dados" do GDD.

| Campo | Tipo | Obrigatório | Restrição |
| --- | --- | --- | --- |
| `id` | texto | sim | minúsculas, dígitos e `_`, começando por letra; igual ao nome do arquivo (RN-001-25) |
| `raridade` | texto | sim | `comum` ou `raro`, os valores que aparecem no GDD; ampliável por spec |
| `valor` | inteiro | sim | mínimo 1 |

Sem campos adicionais (RN-001-22) e sem referências. O item de exemplo é `hyperdrive_cell`, com os valores
do GDD.

## Problema (saída da validação)

| Campo | Conteúdo |
| --- | --- |
| arquivo | Caminho relativo à raiz, com `/` em qualquer sistema |
| campo | Caminho do campo, como `$.fase`, quando houver |
| motivo | Texto em português, com o valor que causou o problema |

Ordenados por arquivo e campo, para que execuções repetidas deem o mesmo relato.

## Gerador (`SeededRng`)

| Operação | Comportamento |
| --- | --- |
| criar com seed | A seed é um inteiro e define toda a sequência |
| `next_int(from, to)` | Sorteia um inteiro no intervalo, incluindo os extremos |

O estado pertence à instância: outros geradores não o afetam (RN-001-15). Novos tipos de sorteio entram com
as specs que precisarem deles.
