---

description: "Modelo de lista de tarefas para implementação de uma feature"
---

# Tarefas: [NOME DA FEATURE]

**Entrada**: [Documentos da feature](./)

**Pré-requisitos**: plan.md e spec.md aprovados; research.md, data-model.md e contracts/, se existirem

**Testes**: OBRIGATÓRIOS, escritos antes da implementação (princípio V da constituição). Todo critério de
aceitação da spec tem ao menos uma tarefa de teste, que cita o ID da regra.

**Organização**: por história, para que cada uma seja implementada e testada de forma independente.
Dentro de cada história: Testes → Dados → Código.

## Formato: `- [ ] [ID] [P?] [História?] Descrição com caminho do arquivo`

- **[P]**: pode rodar em paralelo (arquivos diferentes, sem depender de tarefa incompleta)
- **[História]**: história da spec (US1, US2...); só nas fases de história
- **Tarefa de teste**: DEVE citar o ID da regra verificada (`RN-NNN-MM`), que também aparece no teste
- **Tarefa de dados**: só altera arquivos em `data/`; nunca se mistura com código na mesma tarefa
- **Tarefa de código**: só altera arquivos em `src/`; cita as regras que implementa

## Caminhos

| Caminho | Conteúdo |
| --- | --- |
| `data/schemas/` | Schemas JSON |
| `data/enemies/`, `data/weapons/`, `data/upgrades/`, `data/stages/`, `data/collectibles/`, `data/achievements/` | Conteúdo e valores de balanceamento |
| `src/domain/` | Regras puras, sem herdar de `Node` |
| `src/systems/`, `src/behaviors/` | Nós do Godot que executam as regras e publicam sinais |
| `src/presentation/` | HUD, menus, efeitos e áudio; só escuta sinais |
| `src/platform/` | Save, entrada e Steam |
| `tests/domain/` | Regras puras, em modo headless |
| `tests/systems/` | Cenas pequenas, em modo headless |
| `tests/simulation/` | Runs com bot e seed fixa |

<!--
  ============================================================================
  IMPORTANTE: as tarefas abaixo são EXEMPLOS. O comando /speckit-tasks DEVE
  substituí-las por tarefas reais, derivadas de spec.md, plan.md, data-model.md
  e contracts/, e não deve manter os exemplos no tasks.md gerado.

  A skill /speckit-tasks trata testes como opcionais, "se solicitados". Neste
  projeto a constituição os exige: considere-os SEMPRE solicitados.

  Escreva as tarefas em português do Brasil. Remova subseções sem tarefas,
  exceto a de testes. Não escreva valores de balanceamento nas tarefas.
  O nome dos arquivos de teste segue o framework adotado (GUT ou gdUnit4).
  ============================================================================
-->

## Fase 1: Preparação (Setup)

**Objetivo**: estrutura e configuração necessárias à feature

- [ ] T001 Criar as pastas previstas no plano em src/domain/ e tests/domain/
- [ ] T002 [P] Configurar [ferramenta] em [caminho]

---

## Fase 2: Fundação (Foundational)

**Objetivo**: base compartilhada por todas as histórias

**⚠️ CRÍTICO**: nenhuma história começa antes do fim desta fase

### Testes da Fundação

- [ ] T003 [P] Escrever teste de RN-[NNN]-01 ([resumo]) em tests/domain/test_[base].gd

### Dados da Fundação

- [ ] T004 [P] Criar schema de [entidade] em data/schemas/[entidade].json

### Código da Fundação

- [ ] T005 Implementar [regra base] (RN-[NNN]-01) em src/domain/[base].gd

**Ponto de verificação**: testes da fundação passam e os dados são válidos

---

## Fase 3: História 1 (US1) - [Título] (Prioridade: P1) 🎯 MVP

**Objetivo**: [O que esta história entrega]

**Teste independente**: [Como verificar esta história sozinha]

### Testes da História 1 (OBRIGATÓRIOS) ⚠️

> **Escreva estes testes PRIMEIRO e confirme que FALHAM antes de implementar**

- [ ] T006 [P] [US1] Escrever teste de RN-[NNN]-02 ([resumo]) em tests/domain/test_[regra].gd
- [ ] T007 [P] [US1] Escrever teste de RN-[NNN]-03 ([sinal emitido]) em tests/systems/test_[sistema].gd
- [ ] T008 [P] [US1] Escrever simulação com seed fixa de RN-[NNN]-04 ([faixa esperada]) em tests/simulation/test_[cenario].gd

### Dados da História 1

- [ ] T009 [US1] Estender o schema de [entidade] em data/schemas/[entidade].json
- [ ] T010 [US1] Criar [conteúdo] em data/[tipo]/[id].json e validá-lo pelo schema (depende de T009)

### Código da História 1

- [ ] T011 [US1] Implementar [regra] (RN-[NNN]-02, RN-[NNN]-04) em src/domain/[regra].gd
- [ ] T012 [US1] Executar a regra e publicar [sinal] (RN-[NNN]-03) em src/systems/[sistema].gd (depende de T011)
- [ ] T013 [US1] Exibir [elemento] ao receber [sinal] em src/presentation/[area]/[elemento].gd (depende de T012)

**Ponto de verificação**: todos os testes da História 1 passam e ela funciona sozinha

---

## Fase 4: História 2 (US2) - [Título] (Prioridade: P2)

**Objetivo**: [O que esta história entrega]

**Teste independente**: [Como verificar esta história sozinha]

### Testes da História 2 (OBRIGATÓRIOS) ⚠️

- [ ] T014 [P] [US2] Escrever teste de RN-[NNN]-05 ([resumo]) em tests/domain/test_[regra].gd

### Dados da História 2

- [ ] T015 [P] [US2] Criar [conteúdo] em data/[tipo]/[id].json e validá-lo pelo schema

### Código da História 2

- [ ] T016 [US2] Implementar [regra] (RN-[NNN]-05) em src/domain/[regra].gd

**Ponto de verificação**: Histórias 1 e 2 funcionam, juntas e separadas

---

[Acrescente uma fase por história, no mesmo padrão]

---

## Fase N: Acabamento e Definição de Pronto (Polish)

**Objetivo**: ajustes que atravessam histórias e verificação final da spec

- [ ] TXXX Refatorar [o quê] em [caminho], mantendo os testes verdes
- [ ] TXXX Executar o teste de carga em tests/simulation/ (se a feature afetar a densidade da tela)
- [ ] TXXX Confirmar que todo critério de aceitação tem teste que passa e cita o ID da regra
- [ ] TXXX Confirmar que os dados novos em data/ são válidos pelos schemas
- [ ] TXXX Confirmar que nenhuma regra em src/ está fora de spec.md
- [ ] TXXX Jogar manualmente por 10 minutos sem erro (verificação humana)
- [ ] TXXX Atualizar spec.md com o que mudou durante a implementação

---

## Cobertura das Regras

<!-- Uma linha por regra da spec. Regra sem tarefa de teste é lacuna: corrija antes de implementar. -->

| Regra | Tarefas de teste | Tarefas de dados | Tarefas de código |
| --- | --- | --- | --- |
| RN-[NNN]-01 | T003 | T004 | T005 |
| RN-[NNN]-02 | T006 | T009, T010 | T011 |

---

## Dependências e Ordem de Execução

- **Preparação**: sem dependências
- **Fundação**: depende da Preparação e bloqueia todas as histórias
- **Histórias**: dependem da Fundação; seguem a ordem de prioridade (P1 → P2 → P3)
- **Acabamento**: depende de todas as histórias desejadas

Dentro de cada história:

1. Testes escritos e falhando
2. Dados: schema antes do conteúdo
3. Código, de baixo para cima: domínio → sistemas → apresentação

### Exemplo de Paralelismo: História 1

```text
T006 em tests/domain/test_[regra].gd
T007 em tests/systems/test_[sistema].gd
T008 em tests/simulation/test_[cenario].gd
```

---

## Estratégia de Implementação

1. Concluir Preparação e Fundação
2. Concluir a História 1 e **PARAR para validar**: ela é o MVP da feature
3. Acrescentar uma história por vez, sem quebrar as anteriores
4. Fechar com o Acabamento e a definição de pronto

## Notas

- Commits em português do Brasil, por tarefa ou grupo lógico, citando os IDs das regras
- Evite tarefas vagas, conflitos no mesmo arquivo e dependências entre histórias que impeçam testá-las
  sozinhas
