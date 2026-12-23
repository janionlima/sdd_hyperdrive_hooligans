# Contrato: convenções dos schemas

Todo arquivo em `data/schemas/` é um JSON Schema draft 2020-12 e segue estas regras. Violá-las torna o
schema malformado (RN-001-07).

1. `x-pasta`, na raiz, diz que pasta de `data/` o schema valida, como `"collectibles"`. Cada pasta tem no
   máximo um schema.
2. A raiz é um objeto com `id` obrigatório.
3. Todo objeto, em qualquer nível, declara `"additionalProperties": false` (RN-001-22).
   Pelo mesmo motivo, todo campo declara o tipo (`type`, `enum`, `const`, `$ref` ou alternativas) e toda
   lista declara `items`: sem isso, um objeto com campos desconhecidos passaria.
4. `x-referencia` marca um campo de texto como referência e diz a pasta do tipo apontado, como `"stages"`.
   A pasta precisa ter schema. Valores `null` permitidos pelo schema não são conferidos.

Exemplo de campo de referência:

```json
"chefe": { "type": "string", "x-referencia": "bosses" }
```

## Regras sobre os dados

| Situação | Resultado |
| --- | --- |
| JSON malformado, chave repetida no mesmo objeto, `NaN` ou `Infinity` | falha (RN-001-06) |
| Arquivo fora de uma pasta de tipo, ou pasta sem schema | falha (RN-001-06) |
| Arquivo cujo conteúdo não é um único objeto | falha (RN-001-25) |
| Nome diferente do `id`, inclusive só em maiúsculas | falha (RN-001-25) |
| `id` repetido na mesma pasta de tipo, incluindo subpastas | falha, citando os dois arquivos (RN-001-08) |
| Arquivo que não é JSON, como `.gitkeep` | não é dado; não conta |

Um item inválido por outro motivo ainda conta como existente para as referências, para que um erro não gere
outros falsos.
