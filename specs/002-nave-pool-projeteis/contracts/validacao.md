# Contrato: validação no carregamento

Complementa as [convenções dos schemas](../../001-projeto-base-ci/contracts/schemas.md), que continuam
valendo sem mudança (RN-002-26).

## O que é validado

Ao iniciar, o jogo lê todos os arquivos das pastas `ships`, `weapons` e `projectiles` e os schemas delas.
Qualquer problema impede a partida. As demais pastas entram quando o jogo passar a carregá-las.

## Palavras-chave aceitas pelo jogo

| Grupo | Palavras-chave |
| --- | --- |
| Valor | `type` (um só tipo: `object`, `array`, `string`, `number`, `integer`, `boolean`), `enum`, `pattern`, `minLength`, `minimum`, `exclusiveMinimum` |
| Estrutura | `properties`, `required`, `additionalProperties: false`, `items`, `minItems` |
| Projeto | `x-pasta`, `x-referencia` |
| Sem efeito | `$schema`, `title`, `description` |

Qualquer outra é relatada como problema do schema. Para usar uma nova, acrescente-a ao validador do jogo e à
lista de paridade.

## Formato do problema

Arquivo, campo (`$.niveis[0].dano`, ou vazio) e motivo, em português, como em `validar_dados.py`. O jogo
relata todos de uma vez, na tela e no log de erros. A etapa `cena` lê esse log e falha.

## Paridade com `validar_dados.py`

`tests/fixtures/paridade_validacao.json` contém casos com os arquivos de `data/` como texto e os problemas
esperados (arquivo e campo). O pytest e o gdUnit4 rodam todos. O texto do motivo não é comparado.

Casos mínimos: dado válido; campo ausente; campo desconhecido, também aninhado; tipo errado; valor abaixo do
mínimo; número fracionário em campo inteiro; lista vazia; referência inexistente; nome diferente do `id`;
`id` repetido; conteúdo que não é objeto; chave repetida; vírgula sobrando; `01`; `1.`; `NaN`; `1e999`;
quebra de linha em texto; schema malformado; tipo sem schema.
