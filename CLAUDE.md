# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Regras do projeto

- O jogo é Hyperdrive Hooligans; a referência de design é `docs/gdd.md`.
- Specs, planos, tarefas e mensagens de commit são escritos em português do Brasil.
- Seguimos SDD com Spec Kit: nenhum código sem spec aprovada.
- Stack: Godot 4 com GDScript; testes com gdUnit4 em modo headless; ferramentas em Python (`tools/`).
- Valores de balanceamento nunca ficam no código: só em `data/`, em arquivos JSON validados por schema.
- Testes e commits citam o ID da regra de negócio (ex.: `RN-004-02`).

## Estado atual

Hyperdrive Hooligans é um shmup de rolagem lateral com loop de survivors-like, single-player, para Steam (Windows, Linux, Steam Deck). A spec 001 criou o esqueleto e a verificação automática; a 002, a nave pilotável, o tiro automático, o dano e o pool de projéteis. **Ainda não há inimigos nem colisão** (spec 003). O dano só vem do comando de depuração, tecla K.

## Comandos

Exigem `uv` e o Godot 4.7.2 exato, em `GODOT_BIN` ou no `PATH`. Preparação de um clone: `README.md`.

- Tudo, como no hook e no GitHub: `uv run python tools/verificar.py`
- Uma etapa: `uv run python tools/verificar.py dados` (ou `ferramentas`, `testes`, `cena`, `carga`)
- Um arquivo de testes do jogo (menor unidade que o gdUnit4 aceita na linha de comando; importe antes com `--import` se criou um `class_name`): `& $env:GODOT_BIN --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a res://tests/domain/seeded_rng_test.gd`
- Medir o desempenho com 1.000 projéteis, na tela, por 60 s: `uv run python tools/carga.py`. É esta medição que vale para a meta; a etapa `carga` só acusa regressões grandes. A do Steam Deck (`--fps 60`) está pendente até o portão da etapa 2.
- Um teste das ferramentas: `uv run pytest -n 0 tools/tests/test_itens.py -k campo_desconhecido`

O código de saída do Godot e do gdUnit4 não basta: ambos terminam com 0 em alguns erros. Por isso, use `verificar.py` para concluir que algo passou.

O `--import`, usado pelas etapas `testes`, `cena` e `carga`, restaura as abas da última sessão do editor: um JSON de `data/` que ficou aberto nele é regravado com tabulações. Feche essas abas no editor do Godot.

**Envio à `main`**: o GitHub só aceita commits já verificados, sem isenção. Envie `git push origin main:verificar`, espere `verificacao` passar, faça `git push origin main` e apague o branch `verificar`. O hook de pre-push verifica o commit enviado e leva cerca de 1 minuto e meio.

Consulte a seção pertinente do GDD antes de escrever uma spec ou plano; o "Roadmap de specs" define a numeração (000 a 025) e o portão de cada etapa.

No código, o GDD usa inglês para pastas e sinais (`enemy_killed`) e português para IDs e campos dos dados (`drone_bolha`, `dano_contato`).

## Fluxo de trabalho (SDD)

A única exceção à regra de spec aprovada são os spikes, protótipos descartáveis para testar diversão. O ciclo usa as skills do Spec Kit:

`/speckit-specify` → `/speckit-clarify` (opcional) → `/speckit-plan` → `/speckit-tasks` → `/speckit-analyze` (opcional) → `/speckit-implement`

- **A aprovação de cada etapa é humana**: não passe da spec ao plano, nem do plano às tarefas, por conta própria.
- Cada regra de negócio tem ID `RN-NNN-MM` (spec e regra), citado também pelos critérios de aceitação (Dado/Quando/Então).
- Cada critério de aceitação vira um teste automatizado, escrito antes da implementação.
- Se jogo e spec divergirem, corrija um dos dois explicitamente. Não implemente regra que não esteja na spec.
- Valores de balanceamento também não entram no texto da spec: ela define a regra, o dado define o número.

Os templates de spec e de tarefas foram adaptados ao projeto. **Edite-os em `.specify/templates/overrides/`**: essas cópias têm prioridade sobre as de `.specify/templates/`, que não têm efeito enquanto o override existir. Testes são sempre obrigatórios em `tasks.md`, embora a skill `/speckit-tasks` os trate como opcionais. Onde as skills falam em `FR-###` e `SC-###`, use `RN-NNN-MM` e `CS-NNN-MM`; a equivalência completa está no comentário inicial do template de spec.

### Spec Kit

- Os scripts são PowerShell, em `.specify/scripts/powershell/`. Para ver a feature ativa e seus caminhos: `.\.specify\scripts\powershell\check-prerequisites.ps1 -PathsOnly`
- A feature ativa vem de `SPECIFY_FEATURE_DIRECTORY` ou, na falta dela, de `.specify/feature.json` (local, ignorado pelo git), não do branch atual.
- A constituição é `.specify/memory/constitution.md` e prevalece sobre o GDD, as specs e os planos. Alterá-la exige emenda com nova versão e justificativa (`/speckit-constitution`).

## Arquitetura

Camadas cujas dependências apontam só para baixo:

1. **Apresentação** (`src/presentation/`): HUD, menus, efeitos, áudio. Só escuta sinais; nunca altera o estado do jogo.
2. **Sistemas** (`src/systems/`, `src/behaviors/`): nós do Godot que executam as regras do domínio e publicam sinais no barramento de eventos (`enemy_killed`, `level_up`, `collectible_dropped`).
3. **Domínio** (`src/domain/`): regras puras (XP, sorteio, dano, drops, economia do hangar). As classes não herdam de `Node` e são testáveis em modo headless.
4. **Dados** (`data/`): JSON validado por schema (`data/schemas/`) na CI (`tools/validar_dados.py`) e pelo jogo ao carregar (`src/domain/data/`). Convenções dos schemas: `specs/001-projeto-base-ci/contracts/schemas.md`. Dado inválido ou referência inexistente quebra o build.

A **Plataforma** (`src/platform/`) reúne save com migração de versão, entrada e Steamworks.

As duas validações devem dar o mesmo resultado: ao mudar uma regra, ou usar no schema uma palavra-chave nova, altere ambas e acrescente o caso a `tests/fixtures/paridade_validacao.json`, que os dois conjuntos de testes leem. O jogo recusa palavras-chave que não conhece; ver `specs/002-nave-pool-projeteis/contracts/validacao.md`.

Restrições que atravessam as camadas:

- Conteúdo novo (inimigo, upgrade, fase) deve ser só um arquivo de dados, combinando componentes existentes de movimento, tiro e ambiente.
- Todo sorteio usa o RNG com seed da run (`SeededRng`); uma seed precisa reproduzir a run, e os testes de simulação com bots dependem disso.
- Projéteis, inimigos e itens usam pool de objetos. Projéteis são listas compactas em `ProjectileSystem`, não nós: a colisão será feita sobre as listas, e o índice de um projétil só vale até o próximo passo. A meta é 60 FPS no Steam Deck com 300 inimigos e 1.000 projéteis.
- Magenta e laranja brilhantes com borda branca são reservados aos projéteis inimigos; não os use no cenário nem nos tiros do jogador.

Os testes se dividem em `tests/domain/`, `tests/systems/` (cenas pequenas em headless) e `tests/simulation/` (milhares de runs com seed fixa, verificando faixas de balanceamento), além da validação dos dados. Os testes das ferramentas ficam em `tools/tests/` (pytest).
