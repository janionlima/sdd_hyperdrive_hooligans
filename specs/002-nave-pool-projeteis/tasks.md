---

description: "Tarefas da spec 002: nave do jogador e pool de projéteis"
---

# Tarefas: Nave do jogador e pool de projéteis

**Entrada**: [Documentos da feature](./)

**Status**: Aprovado em 2026-12-23

**Pré-requisitos**: [spec.md](./spec.md) e [plan.md](./plan.md), aprovados; [research.md](./research.md),
[data-model.md](./data-model.md), [contracts/](./contracts/) e [quickstart.md](./quickstart.md)

**Testes**: OBRIGATÓRIOS, escritos antes da implementação (princípio V da constituição). Cada tarefa de teste
cita o ID da regra, que também aparece no próprio teste.

**Organização**: por história. Dentro de cada uma: Testes → Dados → Código.

## Formato: `- [ ] [ID] [P?] [História?] Descrição com caminho do arquivo`

- **[P]**: pode rodar em paralelo (arquivos diferentes, sem depender de tarefa incompleta)
- **[História]**: US1 a US4; só nas fases de história
- **(pessoa)**: precisa de uma ação ou autorização humana
- **Tarefa de dados**: só altera `data/`; nunca se mistura com código

## Caminhos

| Caminho | Conteúdo |
| --- | --- |
| `data/schemas/`, `data/ships/`, `data/weapons/`, `data/projectiles/` | Schemas e valores de balanceamento |
| `src/domain/` | Regras puras, sem `Node` e sem acesso a arquivos |
| `src/systems/` | Nós que executam as regras e publicam sinais |
| `src/presentation/` | Desenho e montagem da cena; não altera o estado do jogo |
| `src/platform/` | Entrada |
| `tests/domain/`, `tests/systems/` | gdUnit4, em modo headless |
| `tests/load/`, `tests/fixtures/` | Teste de carga e amostras de paridade |
| `tools/`, `tools/tests/` | Ferramentas em Python e seus testes |

---

## Fase 1: Preparação (Setup)

**Objetivo**: configuração do projeto usada por todas as histórias

- [X] T001 Em `project.godot`, declarar `window/stretch/aspect="keep"` e as ações de entrada de `contracts/eventos.md` (`key_*`, `dpad_*`, `stick_*` com zona neutra, `debug_damage`), e confirmar que `uv run python tools/verificar.py` continua passando (RN-002-01, RN-002-05)

---

## Fase 2: Fundação (Foundational)

**Objetivo**: os dados da nave, da arma e do projétil, validados no build e no carregamento. A spec lista a
RN-002-25 e a RN-002-26 na US1; ficam aqui porque todas as histórias dependem delas

**⚠️ CRÍTICO**: nenhuma história começa antes do fim desta fase

### Testes da Fundação

- [X] T002 Criar `tests/fixtures/paridade_validacao.json`, com todos os casos mínimos de `contracts/validacao.md`: arquivos de `data/` como texto e os problemas esperados, por arquivo e campo (RN-002-26)
- [X] T003 Escrever teste de RN-002-26 em `tools/tests/test_paridade.py`: `validar_dados.py` aponta exatamente os arquivos e campos esperados em cada caso (CS-002-05; depende de T002)
- [X] T004 [P] Escrever testes de RN-002-25 em `tools/tests/test_dados_nave.py`, com os schemas reais copiados para uma pasta temporária: dados válidos passam; arma inexistente, projétil inexistente, arma sem nível e casco máximo zero geram os quatro problemas em uma execução; cada restrição de `data-model.md` recusa um valor fora dela
- [X] T005 [P] Escrever testes de RN-002-26 em `tests/domain/strict_json_test.gd`: aceita JSON válido, com escapes e aninhamento; recusa cada caso de D4 em `research.md`, com linha e coluna
- [X] T006 [P] Escrever testes de RN-002-26 em `tests/domain/schema_validator_test.gd`: cada palavra-chave de `contracts/validacao.md` aceita e recusa um valor; palavra-chave desconhecida é problema; os três schemas do repositório só usam as aceitas
- [X] T007 Escrever testes de RN-002-26 em `tests/domain/data_catalog_test.gd`: todos os casos de `tests/fixtures/paridade_validacao.json` geram os arquivos e campos esperados; dados válidos são encontrados por tipo e `id` (CS-002-05; depende de T002)
- [X] T008 [P] Escrever testes de RN-002-26 em `tests/systems/data_files_test.gd`: lê schemas e itens das pastas pedidas, inclusive subpastas, a partir de uma raiz informada; arquivo ilegível vira problema; os dados do repositório carregam sem problemas

### Dados da Fundação

- [X] T009 [P] Criar `data/schemas/projectile.json`, com os campos definidos em data-model.md: `Tipo de projétil.id`, `Tipo de projétil.velocidade` e `Tipo de projétil.raio` (RN-002-25)
- [X] T010 [P] Criar `data/schemas/weapon.json`, com os campos definidos em data-model.md: `Arma.id`, `Arma.projetil`, `Arma.espacamento`, `Arma.niveis`, `Arma.niveis[].dano`, `Arma.niveis[].cadencia_s` e `Arma.niveis[].projeteis` (RN-002-25)
- [X] T011 [P] Criar `data/schemas/ship.json`, com os campos definidos em data-model.md: `Nave.id`, `Nave.nome`, `Nave.velocidade`, `Nave.casco_max`, `Nave.invulnerabilidade_s`, `Nave.tamanho`, `Nave.hitbox_raio` e `Nave.arma_inicial` (RN-002-25)
- [X] T012 Criar `data/projectiles/pulso_laser.json`, `data/weapons/laser_pulsante.json` (só o nível 1) e `data/ships/nave_inicial.json`, com os valores do GDD quando ele os define; remover `data/weapons/.gitkeep` (RN-002-25; depende de T009, T010 e T011)

### Código da Fundação

- [X] T013 [P] Em `tools/validar_dados.py`, recusar número que vira infinito, como `1e999` (RN-002-26; corrige a RN-001-06)
- [X] T014 [P] Implementar o leitor estrito em `src/domain/data/strict_json.gd` (RN-002-26)
- [X] T015 [P] Implementar em `src/domain/data/schema_validator.gd` o subconjunto de JSON Schema de `contracts/validacao.md`, incluindo as convenções dos schemas (RN-002-26)
- [X] T016 Implementar em `src/domain/data/data_catalog.gd` a validação dos textos recebidos: nomes, `id` repetido, tipo sem schema, conteúdo e referências, com todos os problemas de uma vez; e a busca por tipo e `id` (RN-002-26; depende de T014 e T015)
- [X] T017 Implementar em `src/systems/data_files.gd` a leitura das pastas e a entrega dos textos ao catálogo; remover `src/systems/.gitkeep` (RN-002-26; depende de T016)

**Ponto de verificação**: as etapas `ferramentas`, `dados` e `testes` passam; as duas validações concordam em
todos os casos de paridade

---

## Fase 3: História 1 (US1) - Pilotar a nave (Prioridade: P1) 🎯 MVP

**Objetivo**: a nave se move pela tela, com teclado e controle, sobre um fundo que corre

**Teste independente**: abrir o jogo, mover a nave nas 8 direções com teclado e com controle e encostá-la nas
quatro bordas

### Testes da História 1 (OBRIGATÓRIOS) ⚠️

> **Escreva estes testes PRIMEIRO e confirme que FALHAM antes de implementar**

- [X] T018 [P] [US1] Escrever testes de RN-002-01, RN-002-02, RN-002-03 e RN-002-04 em `tests/domain/movement_test.gd`: conversão em 8 direções, com zona neutra; opostos se anulam; grupos se combinam sem passar da velocidade, inclusive tecla contra analógico a meio curso; diagonal com a mesma velocidade; limite nas quatro bordas e nos quatro cantos; deslizar pela borda
- [X] T019 [P] [US1] Escrever testes de RN-002-01 e RN-002-03 em `tests/systems/player_input_test.gd`, com `Input.parse_input_event` e `flush_buffered_events`: setas, WASD, direcional e analógico; soltar para a nave; desconexão, pelo sinal, zera o controle e mantém o teclado. Liberar as ações ao fim de cada teste
- [X] T020 [P] [US1] Escrever testes de RN-002-02 e RN-002-04 em `tests/systems/run_movement_test.gd`: `Run.advance` por 1 segundo, em passos de 1/30, 1/60 e 1/120, dá o mesmo deslocamento; a nave usa velocidade e tamanho do dado recebido
- [X] T021 [P] [US1] Escrever teste de RN-002-05 em `tests/systems/play_area_test.gd`: a área visível é a mesma e aparece inteira em janelas 16:9, 16:10 e 21:9; restaurar o tamanho da janela ao final
- [X] T022 [P] [US1] Escrever testes de RN-002-26 em `tests/systems/main_test.gd`, com raízes de dados temporárias: dado inválido, JSON malformado, campo desconhecido e referência inexistente não criam a `Run` e mostram arquivo, campo e motivo; os dados do repositório criam a `Run` com a nave e a arma deles
- [X] T023 [P] [US1] Escrever testes de RN-002-30 em `tests/systems/palette_test.gd`: magenta e laranja brilhantes pertencem à família reservada; nenhuma cor da paleta usada por nave, ponto da hitbox, tiros e fundo pertence a ela
- [X] T024 [P] [US1] Escrever teste de RN-002-31 em `tests/systems/background_test.gd`: o fundo anda sempre para a esquerda, cobre toda a área antes, durante e depois da repetição, e a posição da nave não muda

### Código da História 1

- [X] T025 [P] [US1] Implementar direções, combinação e limites em `src/domain/movement.gd` (RN-002-01 a RN-002-04)
- [X] T026 [US1] Implementar a leitura dos três grupos de ações e a desconexão em `src/platform/player_input.gd`; remover `src/platform/.gitkeep` (RN-002-01, RN-002-03; depende de T025)
- [X] T027 [US1] Implementar a nave, criada a partir do seu dado, em `src/systems/ship.gd` (RN-002-02, RN-002-04; depende de T025)
- [X] T028 [US1] Implementar a partida em `src/systems/run.gd`: `advance(delta)` como único ponto que move o tempo, chamado por `_physics_process`, com a entrada injetada (RN-002-02; depende de T027)
- [X] T029 [P] [US1] Criar `src/presentation/palette.gd`, com as cores e a definição da família reservada (RN-002-30)
- [X] T030 [US1] Implementar o desenho provisório da nave, no tamanho do dado, em `src/presentation/ship_view.gd` (RN-002-04, RN-002-30; depende de T027 e T029)
- [X] T031 [US1] Implementar o fundo provisório em `src/presentation/background.gd` (RN-002-30, RN-002-31; depende de T029)
- [X] T032 [P] [US1] Implementar a tela com a lista de problemas em `src/presentation/data_error_screen.gd` (RN-002-26)
- [X] T033 [US1] Montar a cena em `src/presentation/main.gd` e `src/presentation/main.tscn`: carregar os dados de uma raiz configurável; com problemas, mostrar a tela e registrar cada um no log de erros; sem problemas, criar a partida e suas visões (RN-002-26; depende de T017, T026, T028, T030, T031 e T032)

**Ponto de verificação**: todos os testes passam, inclusive o da cena principal da spec 001; a etapa `cena`
passa; a nave é pilotável no jogo

---

## Fase 4: História 2 (US2) - Atirar sem apertar nada (Prioridade: P1)

**Objetivo**: a arma inicial dispara sozinha, no ritmo do seu dado

**Teste independente**: abrir o jogo sem tocar em nada e ver os tiros saírem para a direita

### Testes da História 2 (OBRIGATÓRIOS) ⚠️

- [X] T034 [P] [US2] Escrever testes de RN-002-15 e RN-002-16 em `tests/domain/fire_timer_test.gd`: primeiro disparo imediato; 41 disparos em 10,1 s com intervalo de 0,25 s, em passos de 1/30, 1/60 e 1/120; 101 disparos com intervalo menor que um quadro; atraso devolvido para cada disparo
- [X] T035 [P] [US2] Escrever testes de RN-002-18 em `tests/domain/shot_pattern_test.gd`: alturas para 1, 2 e 3 projéteis; espaçamento zero
- [X] T036 [P] [US2] Escrever testes de RN-002-17 e RN-002-19 em `tests/systems/projectile_system_test.gd`: linha reta, 900 unidades em 1 segundo com os três tamanhos de passo; o projétil leva o dano recebido; nasce avançado pelo atraso
- [X] T037 [P] [US2] Escrever testes de RN-002-15 a RN-002-19 em `tests/systems/run_firing_test.gd`: dispara sem comando, da frente da nave, com a arma do dado da nave; usa só o nível 1 de uma arma com dois níveis; três projéteis juntos e paralelos; mover a nave não desvia o projétil
- [X] T038 [P] [US2] Escrever testes de RN-002-29 e RN-002-30 em `tests/systems/projectile_view_test.gd`: transparência entre visível e opaca; cor fora da família reservada; quantidade, posição e raio desenhados iguais aos do sistema

### Código da História 2

- [X] T039 [P] [US2] Implementar a cadência em `src/domain/fire_timer.gd`, com a tolerância de D7 em `research.md` (RN-002-15, RN-002-16)
- [X] T040 [P] [US2] Implementar as alturas do disparo em `src/domain/shot_pattern.gd` (RN-002-18)
- [X] T041 [P] [US2] Implementar em `src/systems/projectile_system.gd` as listas compactas, `spawn`, `advance` e o sinal `updated`; por ora, cada disparo acrescenta um projétil (RN-002-17, RN-002-19)
- [X] T042 [US2] Implementar a arma, no nível 1 do seu dado, em `src/systems/weapon.gd` (RN-002-15 a RN-002-18; depende de T039, T040 e T041)
- [X] T043 [US2] Avançar projéteis e arma em `src/systems/run.gd`, na ordem definida no plano (RN-002-15 a RN-002-19; depende de T042)
- [X] T044 [US2] Implementar o desenho em `MultiMesh`, atualizado pelo sinal `updated`, em `src/presentation/projectile_view.gd` (RN-002-29, RN-002-30; depende de T041)
- [X] T045 [US2] Ligar a visão dos projéteis em `src/presentation/main.gd` (RN-002-29; depende de T043 e T044)

**Ponto de verificação**: nave e tiro funcionam juntos. Até a US4, os projéteis que saem da tela não são
reaproveitados

---

## Fase 5: História 3 (US3) - Sofrer dano e ter uma chance de reagir (Prioridade: P2)

**Objetivo**: casco, invulnerabilidade, hitbox visível e destruição, exercitados pelo comando de depuração

**Teste independente**: com a tecla K, causar dano, ver a nave piscar, confirmar que novos danos são ignorados e
repetir até a destruição

### Testes da História 3 (OBRIGATÓRIOS) ⚠️

- [X] T046 [P] [US3] Escrever testes de RN-002-06, RN-002-07, RN-002-08 e RN-002-09 em `tests/domain/hull_test.gd`: começa cheio; dano reduz até zero; zero e negativo ignorados; dano ignorado na janela, sem prolongá-la; volta a sofrer dano exatamente ao fim, também somando 60 parcelas de 1/60; dois danos no mesmo instante; dano fatal não inicia invulnerabilidade
- [X] T047 [P] [US3] Escrever testes de RN-002-06, RN-002-13 e RN-002-14 em `tests/systems/run_damage_test.gd`: casco do dado; `ship_destroyed` emitido uma vez e só com casco zero; sinais de início e fim da invulnerabilidade; nave destruída não se move, não dispara nem sofre dano; projéteis já disparados seguem
- [X] T048 [P] [US3] Escrever testes de RN-002-10, RN-002-12 e RN-002-14 em `tests/systems/ship_view_test.gd`: alterna ao menos duas vezes durante a invulnerabilidade e termina visível; não pisca fora dela; o ponto não pisca e coincide com a hitbox em posição e tamanho; a nave destruída não aparece
- [X] T049 [P] [US3] Escrever testes de RN-002-11 em `tests/systems/hitbox_test.gd`: em todas as naves de `data/ships/`, a hitbox é menor que o desenho na largura e na altura; continua centrada com a nave em movimento
- [X] T050 [P] [US3] Escrever testes de RN-002-27 e RN-002-28 em `tests/systems/debug_damage_test.gd`: dois acionamentos na mesma invulnerabilidade tiram casco uma vez e informam o casco nas duas; desligado, como na versão distribuída, nada muda; o valor padrão vem de `OS.is_debug_build()`

### Código da História 3

- [X] T051 [P] [US3] Implementar casco e invulnerabilidade em `src/domain/hull.gd`, com a tolerância de D7 em `research.md` (RN-002-06 a RN-002-09)
- [X] T052 [P] [US3] Criar o barramento em `src/systems/events.gd`, com os sinais de `contracts/eventos.md`, e registrá-lo como autoload `Events` em `project.godot` (RN-002-10, RN-002-13)
- [X] T053 [US3] Acrescentar casco, hitbox, `take_damage` e sinais a `src/systems/ship.gd` (RN-002-06 a RN-002-11, RN-002-13; depende de T051 e T052)
- [X] T054 [US3] Em `src/systems/run.gd`, avançar o casco e parar movimento e tiro da nave destruída, mantendo os projéteis (RN-002-09, RN-002-14; depende de T053)
- [X] T055 [US3] Acrescentar piscar, ponto da hitbox e sumiço a `src/presentation/ship_view.gd` (RN-002-10, RN-002-12, RN-002-14; depende de T053)
- [X] T056 [US3] Implementar o comando de depuração, com o casco resultante no log e em um sinal, em `src/systems/debug_damage.gd`, e mostrá-lo na tela em `src/presentation/debug_hull_label.gd` (RN-002-27, RN-002-28; depende de T053)
- [X] T057 [US3] Ligar o comando de depuração em `src/presentation/main.gd` (RN-002-27; depende de T054, T055 e T056)

**Ponto de verificação**: histórias 1 a 3 funcionam juntas, e a tecla K leva a nave até a destruição

---

## Fase 6: História 4 (US4) - Muitos projéteis sem travar (Prioridade: P2)

**Objetivo**: projéteis reaproveitados e a meta de 1.000 ativos medida

**Teste independente**: rodar `uv run python tools/carga.py` e ler o resultado

### Testes da História 4 (OBRIGATÓRIOS) ⚠️

- [X] T058 [P] [US4] Escrever testes de RN-002-20, RN-002-21, RN-002-22 e RN-002-23 em `tests/systems/projectile_pool_test.gd`: capacidade constante em 60 segundos de disparos após o aquecimento; volta ao pool só inteiramente fora, nas quatro bordas; reaproveitado com outro dano, velocidade, raio e tipo; pool de 10 cheio atende o 11º sem interromper os demais, e depois 11 disparos não aumentam a capacidade
- [X] T059 [P] [US4] Escrever testes de RN-002-24 em `tools/tests/test_carga.py`, com relatórios simulados: passa com 99% dos quadros no limite; falha com menos, com projéteis ativos abaixo de 1.000, com capacidade alterada, com erro no log e sem relatório; limite padrão, `--fps` e códigos de saída de `contracts/carga.md`
- [X] T060 [P] [US4] Atualizar `tools/tests/test_verificar.py` para esperar a etapa `carga` depois de `cena`; `tools/tests/test_workflow.py` já exige um passo por etapa (RN-002-24)

### Código da História 4

- [X] T061 [US4] Transformar `src/systems/projectile_system.gd` em pool: liberar por troca com o último ativo, sobrescrever todos os campos ao reaproveitar e dobrar a capacidade quando faltar (RN-002-20 a RN-002-23)
- [X] T062 [US4] Fazer `src/presentation/projectile_view.gd` acompanhar o crescimento da capacidade e desenhar só os ativos (RN-002-23; depende de T061)
- [X] T063 [US4] Criar o teste de carga em `tests/load/projectile_load.tscn` e `tests/load/projectile_load.gd`: a partida real, com 1.000 ativos repostos ao sair, aquecimento, medição do intervalo entre quadros e relatório final (RN-002-24, CS-002-03; depende de T061 e T062)
- [X] T064 [US4] Implementar `tools/carga.py`, que roda o teste com passo fixo e sem sincronismo e avalia o relatório, conforme `contracts/carga.md` (RN-002-24; depende de T063)
- [X] T065 [US4] Acrescentar a etapa `carga`, sem tela e com o limite de regressão, a `tools/verificar.py` e um passo a `.github/workflows/verificacao.yml` (RN-002-24; depende de T064)
- [X] T066 [US4] Rodar `uv run python tools/carga.py` no PC de referência, com outros programas pesados fechados, e registrar o resultado em `specs/002-nave-pool-projeteis/research.md`; se não passar, parar e propor a correção (RN-002-24, CS-002-03; depende de T064)

**Ponto de verificação**: as cinco etapas passam, e a medição no PC cumpre a folga de 2 vezes

---

## Fase 7: Acabamento e Definição de Pronto (Polish)

**Objetivo**: documentação e verificação final da spec

- [X] T067 [P] Atualizar `README.md`: como jogar, comandos da nave, dano de depuração, etapa `carga` e `tools/carga.py`
- [X] T068 [P] Atualizar `CLAUDE.md`: estado atual, etapa `carga`, validação no carregamento e a lista de paridade
- [X] T069 [P] Registrar em `docs/gdd.md`, no portão da etapa 2, a medição pendente no Steam Deck com `tools/carga.py --fps 60` (RN-002-24)
- [X] T070 Medir o tempo do hook com a etapa nova e registrá-lo em `specs/002-nave-pool-projeteis/research.md`
- [X] T071 Confirmar que todo critério de aceitação de `specs/002-nave-pool-projeteis/spec.md` tem teste que passa e cita o ID da regra, com exceção registrada do Steam Deck
- [X] T072 Confirmar que nada em `src/` e `tools/` está fora de `specs/002-nave-pool-projeteis/spec.md`, que nenhum valor de balanceamento está no código e que os dados em `data/` são válidos
- [X] T073 (pessoa) Executar os cenários 1 a 10 de `specs/002-nave-pool-projeteis/quickstart.md`, incluindo a desconexão de um controle real e 10 minutos de jogo sem erro (CS-002-01, CS-002-02, CS-002-04)
- [X] T074 Atualizar `specs/002-nave-pool-projeteis/spec.md` com o que mudou durante a implementação (depende de T073)
- [ ] T075 (pessoa) Autorizar o push à `main` pelo fluxo de `specs/001-projeto-base-ci/contracts/ci.md` e confirmar que `verificacao` passa no GitHub com a etapa `carga`

---

## Cobertura das Regras

| Regra | Tarefas de teste | Tarefas de dados | Tarefas de código |
| --- | --- | --- | --- |
| RN-002-01 | T018, T019 | | T001, T025, T026 |
| RN-002-02 | T018, T020 | T011, T012 | T025, T027, T028 |
| RN-002-03 | T018, T019 | | T025, T026 |
| RN-002-04 | T018, T020 | T011, T012 | T025, T027, T030 |
| RN-002-05 | T021 | | T001 |
| RN-002-06 | T046, T047 | T011, T012 | T051, T053 |
| RN-002-07, 08 | T046 | | T051, T053 |
| RN-002-09 | T046 | T011, T012 | T051, T053, T054 |
| RN-002-10 | T048 | | T052, T055 |
| RN-002-11 | T049 | T011, T012 | T053 |
| RN-002-12 | T048 | | T055 |
| RN-002-13 | T047 | | T052, T053 |
| RN-002-14 | T047, T048 | | T054, T055 |
| RN-002-15 | T034, T037 | T011, T012 | T039, T042, T043 |
| RN-002-16 | T034, T037 | T010, T012 | T039, T042, T043 |
| RN-002-17 | T036, T037 | T010, T012 | T041, T042, T043 |
| RN-002-18 | T035, T037 | T010, T012 | T040, T042, T043 |
| RN-002-19 | T036, T037 | T009, T012 | T041, T043 |
| RN-002-20, 21, 22 | T058 | | T061 |
| RN-002-23 | T058 | | T061, T062 |
| RN-002-24 | T059, T060, T066 | | T063, T064, T065 |
| RN-002-25 | T004 | T009, T010, T011, T012 | |
| RN-002-26 | T003, T005, T006, T007, T008, T022 | | T013, T014, T015, T016, T017, T032, T033 |
| RN-002-27 | T050 | | T056, T057 |
| RN-002-28 | T050 | | T056 |
| RN-002-29 | T038 | | T044, T045 |
| RN-002-30 | T023, T038 | | T029, T030, T031, T044 |
| RN-002-31 | T024 | | T031 |

---

## Dependências e Ordem de Execução

- **Preparação** (T001): sem dependências
- **Fundação** (T002 a T017): depende da Preparação e bloqueia as histórias
- **US1**: depende da Fundação
- **US2**: depende da US1, que cria a nave e a partida
- **US3**: depende da US1; o critério da RN-002-14 sobre projéteis em voo também exige a US2
- **US4**: depende da US2, que cria o sistema de projéteis; não depende da US3
- **Acabamento**: depende de todas as histórias

Arquivos alterados por mais de uma tarefa, que não rodam ao mesmo tempo: `run.gd` (T028, T043, T054),
`ship.gd` (T027, T053), `ship_view.gd` (T030, T055), `projectile_system.gd` (T041, T061),
`projectile_view.gd` (T044, T062), `main.gd` (T033, T045, T057) e `project.godot` (T001, T052).

### Exemplos de Paralelismo

```text
Fundação: T003 a T008, depois de T002; T009, T010 e T011; T013, T014 e T015
US1: T018 a T024; depois T025, T029 e T032
US2: T034 a T038; depois T039, T040 e T041
US3: T046 a T050; depois T051 e T052
US4: T058, T059 e T060
```

---

## Estratégia de Implementação

1. Concluir a Preparação e a Fundação
2. Concluir a US1 e **PARAR para validar**: é o MVP, uma nave pilotável com dados validados
3. Acrescentar a US2: a primeira fatia com tiro
4. Acrescentar a US3 e a US4, uma por vez
5. Fechar com o Acabamento, que para na T073 e na T075, dependentes de uma pessoa

## Notas

- Commits em português do Brasil, na `main`, por tarefa ou grupo lógico, citando os IDs das regras
- Confirme que cada teste falha antes de implementar. No gdUnit4, um teste que cita uma classe ainda
  inexistente não compila, o que também conta como falha
- Os números nas tarefas de teste vêm dos critérios da spec; não são valores de balanceamento
