# Especificação da Feature: [NOME DA FEATURE]

**Spec**: `[NNN-nome-da-feature]`

**Criada em**: [DATE]

**Status**: Rascunho

**Entrada**: Descrição do usuário: "$ARGUMENTS"

<!--
  Escreva a spec em português do Brasil. Ela define O QUÊ e POR QUÊ; o COMO fica em plan.md.
  Valores de balanceamento não entram aqui: a spec define a regra, os arquivos em data/ definem o número.
  Tamanho: a feature deve caber em 1 a 3 semanas de trabalho solo; se não couber, divida.

  Equivalência com os nomes usados pelas skills do Spec Kit:
  - User Scenarios / User Stories (US1, US2...)  -> Histórias
  - Functional Requirements (FR-###)             -> Regras de Negócio (RN-NNN-MM)
  - Acceptance Scenarios                         -> Critérios de Aceitação
  - Edge Cases                                   -> Casos de Limite
  - Key Entities                                 -> Dados Afetados
  - Success Criteria (SC-###)                    -> Critérios de Sucesso (CS-NNN-MM)
  - Assumptions                                  -> Premissas
  Use sempre os IDs RN e CS; não crie IDs FR nem SC.

  Remova os comentários e os exemplos ao preencher.
-->

## Contexto *(obrigatório)*

[Que problema esta feature resolve e qual é o objetivo do jogador. Cite a seção relevante de docs/gdd.md.]

## Histórias *(obrigatório)*

<!--
  Ordene por prioridade (P1 é a mais crítica). Cada história deve poder ser implementada, testada e
  demonstrada sozinha: só com a P1 já deve existir algo que se possa jogar ou verificar.
-->

### História 1 (US1) - [Título curto] (Prioridade: P1)

Como [piloto], quero [ação ou capacidade] para [benefício].

**Por que esta prioridade**: [Valor entregue]

**Teste independente**: [Como verificar esta história sozinha]

**Regras cobertas**: RN-[NNN]-01, RN-[NNN]-02

---

### História 2 (US2) - [Título curto] (Prioridade: P2)

Como [piloto], quero [ação ou capacidade] para [benefício].

**Por que esta prioridade**: [Valor entregue]

**Teste independente**: [Como verificar esta história sozinha]

**Regras cobertas**: RN-[NNN]-03

## Regras de Negócio *(obrigatório)*

<!--
  Uma regra por linha, testável e sem ambiguidade. ID: RN-<número da spec>-<sequência>.
  IDs são estáveis: não renumere nem reutilize, pois testes e commits os citam.
  Para valor ajustável, descreva a regra e aponte o campo do dado.
  Marque dúvidas com [NEEDS CLARIFICATION: pergunta] e repita-as em Questões em Aberto.
-->

- **RN-[NNN]-01**: [Ex.: "Ao subir de nível, o jogo DEVE pausar e oferecer 3 upgrades distintos."]
- **RN-[NNN]-02**: [Ex.: "O XP excedente DEVE ser mantido ao subir de nível."]
- **RN-[NNN]-03**: [Regra]

## Critérios de Aceitação *(obrigatório)*

<!--
  Toda regra precisa de ao menos um critério, e todo critério vira um teste automatizado que cita o ID.
  Números nos cenários são dados de teste, não valores de balanceamento.
-->

**RN-[NNN]-01** (US1) — [Resumo da regra verificada]

```
Dado que [estado inicial]
Quando [ação ou evento]
Então [resultado observável]
E [resultado adicional]
```

**RN-[NNN]-02** (US1) — [Resumo da regra verificada]

```
Dado que [estado inicial]
Quando [ação ou evento]
Então [resultado observável]
```

### Casos de Limite

<!-- Se um caso definir comportamento novo, ele precisa de regra e critério próprios. -->

- O que acontece quando [condição de limite]? [Resposta] (RN-[NNN]-[MM])

## Dados Afetados *(obrigatório)*

<!-- Se a feature não alterar dados, escreva "Nenhum". -->

| Schema | Mudança | Conteúdo |
| --- | --- | --- |
| `data/schemas/[nome].json` | [Criado ou alterado] | [Campos e significado, sem valores de balanceamento] |

## Fora de Escopo *(obrigatório)*

- [O que esta spec deliberadamente não cobre e, se souber, qual spec cobrirá]

## Critérios de Sucesso *(obrigatório)*

<!-- Resultados mensuráveis da feature como um todo, sem citar tecnologia. -->

- **CS-[NNN]-01**: [Ex.: "Em simulação com seed fixa, a mediana de nível fica na faixa definida."]

## Premissas

- [Padrão assumido porque a descrição não especificou, ou dependência de outra spec]

## Questões em Aberto *(obrigatório)*

<!-- Qualquer item aqui bloqueia a aprovação. Quando não houver nenhum, escreva "Nenhuma". -->

- [Decisão pendente]
