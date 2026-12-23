---

description: "Tarefas da spec 001: projeto base e integração contínua"
---

# Tarefas: Projeto base e integração contínua

**Entrada**: [Documentos da feature](./)

**Status**: Aprovado em 2026-12-23; revisado na mesma data, após a análise

**Pré-requisitos**: [spec.md](./spec.md) e [plan.md](./plan.md), aprovados; [research.md](./research.md),
[data-model.md](./data-model.md), [contracts/](./contracts/) e [quickstart.md](./quickstart.md)

**Testes**: OBRIGATÓRIOS, escritos antes da implementação (princípio V da constituição). Cada tarefa de teste
cita o ID da regra, que também aparece no próprio teste.

**Organização**: por história. Dentro de cada uma: Testes → Dados → Código.

## Formato: `- [ ] [ID] [P?] [História?] Descrição com caminho do arquivo`

- **[P]**: pode rodar em paralelo (arquivos diferentes, sem depender de tarefa incompleta)
- **[História]**: US1 a US4; só nas fases de história
- **(pessoa)**: precisa de uma ação ou autorização de quem administra o repositório
- **Tarefa de dados**: só altera `data/`; nunca se mistura com código

## Caminhos

| Caminho | Conteúdo |
| --- | --- |
| `src/`, `data/`, `tests/` | Jogo, conforme o GDD |
| `tools/` | Ferramentas em Python |
| `tools/tests/` | Testes das ferramentas, em pytest; amostras inválidas só em pastas temporárias |
| `.github/`, `.githooks/`, `addons/` | Integração contínua, hook e gdUnit4 |

---

## Fase 1: Preparação (Setup)

**Objetivo**: ferramentas e configuração comuns

- [X] T001 Criar `.gitattributes` (LF em todo texto, binários do Godot marcados) e `.gitignore` (`.godot/`, `.venv/`, `reports/`, `__pycache__/`) na raiz
- [X] T002 Criar `pyproject.toml` (Python 3.12 ou superior; `jsonschema` 4.26; `pytest` e `PyYAML` para desenvolvimento; marcador `remoto`) e gerar `uv.lock` com `uv lock`
- [X] T003 [P] Copiar o gdUnit4 6.2.3, com o arquivo de licença, para `addons/gdUnit4/`
- [X] T004 [P] Criar `project.godot` para Godot 4.7, com resolução lógica de 1920×1080 e ainda sem cena principal
- [X] T005 [P] Criar `tools/.gdignore`, para o Godot não importar as ferramentas

---

## Fase 2: Fundação (Foundational)

**Objetivo**: o orquestrador `verificar.py`, ao qual cada história acrescenta sua etapa

**⚠️ CRÍTICO**: nenhuma história começa antes do fim desta fase

### Testes da Fundação

- [X] T006 Escrever em `tools/tests/test_verificar.py` testes de RN-001-17 e RN-001-19 para o contrato de `contracts/cli.md`: todas as etapas rodam mesmo que uma falhe; o resumo traz `OK` ou `FALHOU` por etapa; códigos 0, 1 e 2; Godot ausente ou de versão diferente dá 2, mesmo que outra etapa falhe, e não impede a etapa `dados`; saída em UTF-8. Usar etapas simuladas: a etapa `ferramentas` roda estes testes, e chamar as reais criaria um laço

### Código da Fundação

- [X] T007 Implementar em `tools/verificar.py` a escolha de etapas, a localização do Godot (`GODOT_BIN` ou `PATH`), a checagem da versão 4.7.2, o resumo e os códigos de saída (RN-001-17, RN-001-19)
- [X] T008 Acrescentar a `tools/verificar.py` a etapa `ferramentas`, que roda o pytest sem os testes `remoto` (RN-001-19)

**Ponto de verificação**: `uv run python tools/verificar.py ferramentas` termina em sucesso

---

## Fase 3: História 1 (US1) - Esqueleto do jogo que abre e roda (Prioridade: P1) 🎯 MVP

**Objetivo**: projeto nas camadas do GDD, com uma cena inicial que roda sem erros

**Teste independente**: clonar, rodar o projeto e ver a cena inicial sem erros

### Testes da História 1 (OBRIGATÓRIOS) ⚠️

> **Escreva estes testes PRIMEIRO e confirme que FALHAM antes de implementar**

- [X] T009 [P] [US1] Escrever teste de RN-001-02 em `tools/tests/test_estrutura.py`: todas as pastas da regra existem, e as vazias têm `.gitkeep`
- [X] T010 [P] [US1] Escrever teste de RN-001-01 em `tools/tests/test_etapa_cena.py`, com projetos temporários: cena sem erros passa; cena com erro de script falha, embora o Godot termine com 0; projeto sem cena principal falha
- [X] T011 [P] [US1] Escrever teste de RN-001-01 em `tests/systems/main_scene_test.gd`: a cena principal configurada carrega e entra na árvore. Até a T031, rodá-lo chamando o gdUnit4 direto

### Dados da História 1

- [X] T012 [P] [US1] Criar `data/enemies/`, `data/weapons/`, `data/upgrades/`, `data/stages/`, `data/achievements/`, `data/schemas/` e `data/collectibles/`, com `.gitkeep` nas que ficam vazias (RN-001-02)

### Código da História 1

- [X] T013 [P] [US1] Criar `src/domain/`, `src/systems/`, `src/behaviors/`, `src/presentation/`, `src/platform/`, `tests/domain/`, `tests/systems/` e `tests/simulation/`, com `.gitkeep` nas que ficam vazias (RN-001-02)
- [X] T014 [US1] Criar a cena inicial em `src/presentation/main.tscn` e defini-la como principal em `project.godot` (RN-001-01; depende de T013)
- [X] T015 [US1] Acrescentar a `tools/verificar.py` a etapa `cena`: roda o jogo por alguns quadros, sem tela, e falha com linha iniciada por `ERROR` ou `SCRIPT ERROR` (RN-001-01)

**Ponto de verificação**: a etapa `cena` passa, o teste da T011 passa no gdUnit4 chamado direto, e o jogo abre no Godot com a cena inicial

---

## Fase 4: História 2 (US2) - Dados inválidos são recusados (Prioridade: P1)

**Objetivo**: validação de todo JSON em `data/`, conforme `contracts/schemas.md`

**Teste independente**: a validação passa com o exemplo do repositório e falha com cada amostra inválida,
apontando o problema

### Testes da História 2 (OBRIGATÓRIOS) ⚠️

- [X] T016 [P] [US2] Escrever testes de RN-001-07 em `tools/tests/test_schemas.py`: schema com JSON malformado, inválido no draft 2020-12, sem `x-pasta`, com `x-pasta` repetida, sem `id` obrigatório, com objeto sem `additionalProperties: false` em qualquer nível e com `x-referencia` para pasta sem schema
- [X] T017 [P] [US2] Escrever testes de RN-001-03, RN-001-04, RN-001-06 e RN-001-22 em `tools/tests/test_itens.py`: dois tipos e subpasta com total conferido; campo ausente; campo desconhecido na raiz e aninhado; JSON malformado, chave repetida, `NaN`, arquivo solto em `data/` e pasta sem schema
- [X] T018 [P] [US2] Escrever testes de RN-001-08 e RN-001-25 em `tools/tests/test_identificadores.py`: `id` repetido em subpastas; nome diferente do `id`, inclusive só em maiúsculas; arquivo com lista de itens
- [X] T019 [P] [US2] Escrever testes de RN-001-05 em `tools/tests/test_referencias.py`: referência existente passa; inexistente falha, citando arquivo, campo e valor; `null` permitido não é conferido; item inválido por outro motivo ainda conta como existente
- [X] T020 [P] [US2] Escrever testes de RN-001-09, RN-001-10 e RN-001-19 em `tools/tests/test_relato.py`: três problemas em uma execução, em ordem estável e no formato de `contracts/cli.md`; códigos 0, 1 e 2; o `data/` do repositório tem ao menos um schema e um item (a validade fica com a etapa `dados`, para que só ela aponte um dado inválido); a etapa `dados` de `tools/verificar.py` passa com dados válidos e falha com inválidos

### Dados da História 2

- [X] T021 [US2] Criar `data/schemas/collectible.json`, com os campos definidos em data-model.md: `Colecionável.id`, `Colecionável.raridade` e `Colecionável.valor`, seguindo `contracts/schemas.md` (RN-001-10)
- [X] T022 [US2] Criar `data/collectibles/hyperdrive_cell.json`, com os valores do GDD (RN-001-10; depende de T021)

### Código da História 2

- [X] T023 [US2] Implementar em `tools/validar_dados.py` a leitura dos schemas e a checagem das convenções (RN-001-07)
- [X] T024 [US2] Implementar em `tools/validar_dados.py` a leitura dos itens, com arquivos ilegíveis, tipo sem schema, nomes e identificadores (RN-001-03, RN-001-06, RN-001-08, RN-001-25; depende de T023)
- [X] T025 [US2] Implementar em `tools/validar_dados.py` a validação contra o schema e as referências, com `x-referencia` (RN-001-04, RN-001-05, RN-001-22; depende de T024)
- [X] T026 [US2] Implementar em `tools/validar_dados.py` a linha de comando e o relato, com os campos do Problema definidos em data-model.md: `Problema.arquivo`, `Problema.campo` e `Problema.motivo` (RN-001-09; depende de T025)
- [X] T027 [US2] Acrescentar a etapa `dados` a `tools/verificar.py` (RN-001-19; depende de T026)

**Ponto de verificação**: a etapa `dados` passa no repositório, e todas as amostras inválidas são recusadas

---

## Fase 5: História 3 (US3) - Regras de domínio testadas sem abrir o editor (Prioridade: P1)

**Objetivo**: um comando que roda os testes do jogo sem tela, provado pelo gerador aleatório com seed

**Teste independente**: o teste do gerador passa; ao quebrar a regra de propósito, o comando falha

### Testes da História 3 (OBRIGATÓRIOS) ⚠️

- [X] T028 [P] [US3] Escrever testes de RN-001-14, RN-001-15 e RN-001-23 em `tests/domain/seeded_rng_test.gd`: 100 valores iguais com a seed 12345 e diferentes com a 54321; sorteios de outros geradores, inclusive o global, não interferem; sequência igual aos valores de referência, obtidos antes direto do Godot 4.7.2; extremos do intervalo incluídos
- [X] T029 [P] [US3] Escrever testes de RN-001-11, RN-001-12 e RN-001-13 em `tools/tests/test_etapa_testes.py`, com projetos temporários: teste que passa; teste que falha, com o nome no relato; nenhum teste; arquivo que não compila. Importar o projeto uma só vez e copiá-lo para cada caso

### Código da História 3

- [X] T030 [P] [US3] Implementar `SeededRng` em `src/domain/seeded_rng.gd`, herdando de `RefCounted`, com a seed na criação e `Gerador.next_int(from, to)` como definido em data-model.md (RN-001-14, RN-001-15, RN-001-23)
- [X] T031 [US3] Acrescentar a `tools/verificar.py` a etapa `testes`: importa o projeto, roda o gdUnit4 em `tests/` sem tela e só passa com código 0 e ao menos um teste no relatório XML (RN-001-11, RN-001-12, RN-001-13)

**Ponto de verificação**: `uv run python tools/verificar.py` passa nas quatro etapas, no Windows

---

## Fase 6: História 4 (US4) - Integração contínua protege o repositório (Prioridade: P2)

**Objetivo**: as mesmas verificações a cada envio, com a `main` protegida

**Teste independente**: um pull request com dado inválido fica bloqueado e é liberado depois da correção

### Testes da História 4 (OBRIGATÓRIOS) ⚠️

- [X] T032 [P] [US4] Escrever testes de RN-001-16, RN-001-17, RN-001-19 e RN-001-24 em `tools/tests/test_workflow.py`: gatilhos; job `verificacao` em Linux, com container fixado por digest; um passo por etapa, com o comando de `contracts/cli.md`, que roda mesmo após falha; permissões só de leitura; ações de terceiros fixadas por commit
- [X] T033 [P] [US4] Escrever testes de RN-001-18 em `tools/tests/test_ruleset.py`: o ruleset está ativo na `main`, exige a verificação com o mesmo nome do job e o branch atualizado com a `main`, e não tem isenções; e um teste `remoto`, que confirma pela API pública a regra ativa, com essa exigência
- [X] T034 [P] [US4] Escrever testes de RN-001-20, RN-001-21 e RN-001-24 em `tools/tests/test_pre_push.py`, com repositórios temporários e um `verificar.py` simulado no commit: ativação com o comando documentado; push válido chega ao remoto; push inválido é impedido, com o motivo; correção sem commit não influencia nem é alterada; apagar branch ou tag não verifica; tag com commit inválido é impedida; vários branches; `GIT_DIR` definida no ambiente não chega ao `verificar.py`; commit sem as ferramentas é impedido

### Código da História 4

- [X] T035 [P] [US4] Criar `.github/workflows/verificacao.yml`, conforme `contracts/ci.md` (RN-001-16, RN-001-17, RN-001-19, RN-001-24)
- [X] T036 [P] [US4] Criar `.github/rulesets/main.json`, conforme `contracts/ci.md`, incluindo a exigência de branch atualizado (RN-001-18)
- [X] T037 [US4] Implementar `tools/pre_push.py`: lê os commits enviados, exporta cada um com `git archive` para uma pasta temporária e roda ali o `verificar.py` do próprio commit, sem as variáveis do Git que apontam para o repositório (RN-001-20)
- [X] T038 [US4] Criar `.githooks/pre-push`, executável, que chama `tools/pre_push.py` e impede o push se o `uv` faltar; depois, ativá-lo neste clone com `git config core.hooksPath .githooks` (RN-001-20, RN-001-21; depende de T037)

### Ativação da História 4

- [X] T039 [US4] (pessoa) Autorizar o push da `main` com `.github/workflows/verificacao.yml` e confirmar que `verificacao` passa no GitHub (RN-001-16, RN-001-24)
- [X] T040 [US4] Medir o tempo dessa execução e o do hook no push da T039, e registrá-los em `specs/001-projeto-base-ci/research.md`; acima de 5 minutos no GitHub, propor a imagem enxuta do plano; se o hook passar muito de 1 minuto, propor como reduzi-lo (CS-001-03; depende de T039)
- [X] T041 [US4] (pessoa) Importar `.github/rulesets/main.json` em Settings → Rules → Rulesets (RN-001-18; depende de T039)
- [X] T042 [US4] Rodar `uv run pytest tools/tests -m remoto` e confirmar a regra ativa, com `tools/tests/test_ruleset.py` (RN-001-18; depende de T041)
- [ ] T043 [US4] (pessoa) Executar os cenários 3 a 7 de `specs/001-projeto-base-ci/quickstart.md`, com pull request de teste, e apagar o branch ao final (RN-001-16 a RN-001-20; depende de T042)

**Ponto de verificação**: a `main` remota recusa commits sem verificação aprovada

---

## Fase 7: Acabamento e Definição de Pronto (Polish)

**Objetivo**: documentação e verificação final da spec

- [X] T044 [P] Criar `README.md` com pré-requisitos, preparação do clone, ativação do hook e fluxo de envio à `main` (CS-001-01, RN-001-21)
- [X] T045 [P] Atualizar `CLAUDE.md`: estado atual, comandos de verificação, como rodar um único teste em gdUnit4 e em pytest, fluxo de envio e a escolha do gdUnit4
- [X] T046 Rodar `uv run python tools/verificar.py` dez vezes no mesmo commit e confirmar resultados iguais (CS-001-04)
- [X] T047 Seguir só o `README.md` em um clone novo e confirmar as quatro etapas `OK` em menos de 10 minutos (CS-001-01; depende de T044)
- [X] T048 Confirmar que todo critério de aceitação de `specs/001-projeto-base-ci/spec.md` tem teste que passa e cita o ID da regra
- [X] T049 Confirmar que nada em `src/` e `tools/` está fora de `specs/001-projeto-base-ci/spec.md` e que os dados em `data/` são válidos
- [ ] T050 (pessoa) Deixar a cena `src/presentation/main.tscn` rodando por 10 minutos sem erro
- [ ] T051 Atualizar `specs/001-projeto-base-ci/spec.md` com o que mudou durante a implementação

---

## Cobertura das Regras

| Regra | Tarefas de teste | Tarefas de dados | Tarefas de código |
| --- | --- | --- | --- |
| RN-001-01 | T010, T011 | | T014, T015 |
| RN-001-02 | T009 | T012 | T013 |
| RN-001-03 | T017 | | T024 |
| RN-001-04 | T017 | | T025 |
| RN-001-05 | T019 | | T025 |
| RN-001-06 | T017 | | T024 |
| RN-001-07 | T016 | | T023 |
| RN-001-08 | T018 | | T024 |
| RN-001-09 | T020 | | T026 |
| RN-001-10 | T020 | T021, T022 | |
| RN-001-11, 12, 13 | T029 | | T031 |
| RN-001-14, 15, 23 | T028 | | T030 |
| RN-001-16 | T032 | | T035, T039 |
| RN-001-17 | T006, T032 | | T007, T035 |
| RN-001-18 | T033, T042 | | T036, T041 |
| RN-001-19 | T006, T020, T032 | | T007, T008, T027, T035 |
| RN-001-20 | T034 | | T037, T038 |
| RN-001-21 | T034 | | T038, T044 |
| RN-001-22 | T017 | | T025 |
| RN-001-24 | T032, T034 | | T035, T039 |
| RN-001-25 | T018 | | T024 |

---

## Dependências e Ordem de Execução

- **Preparação** (T001 a T005): sem dependências externas
- **Fundação** (T006 a T008): depende da Preparação e bloqueia as histórias
- **US1, US2 e US3**: dependem só da Fundação e podem ser testadas sozinhas. As pastas de T012 e T013 são
  criadas na US1; se outra história vier antes, ela cria as que usar
- **US4**: depende das etapas `cena` (T015), `dados` (T027) e `testes` (T031)
- **Acabamento**: depende de todas as histórias

T007, T008, T015, T027 e T031 alteram `tools/verificar.py` e não rodam ao mesmo tempo. O mesmo vale para
T023 a T026, em `tools/validar_dados.py`.

### Exemplos de Paralelismo

```text
US1: T009, T010 e T011; depois T012 e T013
US2: T016, T017, T018, T019 e T020
US3: T028 e T029
US4: T032, T033 e T034; depois T035 e T036
```

---

## Estratégia de Implementação

1. Concluir a Preparação e a Fundação
2. Concluir a US1 e **PARAR para validar**: é o MVP, um projeto que abre e roda
3. Acrescentar US2 e US3, que formam o portão da etapa
4. Acrescentar a US4 e parar em T039 e T041, que dependem de quem administra o repositório
5. Fechar com o Acabamento

## Notas

- Commits em português do Brasil, na `main`, por tarefa ou grupo lógico, citando os IDs das regras
- Confirme que cada teste falha antes de implementar
- Ativar o ruleset (T041) antes de `verificacao` passar (T039) travaria a `main`
