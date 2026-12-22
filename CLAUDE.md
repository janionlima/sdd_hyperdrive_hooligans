# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Regras do projeto

- O jogo é Hyperdrive Hooligans; a referência de design é `docs/gdd.md`.
- Specs, planos, tarefas e mensagens de commit são escritos em português do Brasil.
- Seguimos SDD com Spec Kit: nenhum código sem spec aprovada.
- Stack: Godot 4 com GDScript; testes com GUT ou gdUnit4 em modo headless.
- Valores de balanceamento nunca ficam no código: só em `data/`, em arquivos JSON validados por schema.
- Testes e commits citam o ID da regra de negócio (ex.: `RN-004-02`).

## Estado atual

Hyperdrive Hooligans é um shmup de rolagem lateral com loop de survivors-like, single-player, para Steam (Windows, Linux, Steam Deck). **Ainda não há código do jogo**: o repositório contém só o GDD (`docs/gdd.md`) e a estrutura do Spec Kit. Não existem comandos de build, lint ou teste; eles chegam com a spec 001 (projeto base e integração contínua). Atualize este arquivo quando existirem, incluindo como rodar um único teste.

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

## Arquitetura planejada

Camadas cujas dependências apontam só para baixo:

1. **Apresentação** (`src/presentation/`): HUD, menus, efeitos, áudio. Só escuta sinais; nunca altera o estado do jogo.
2. **Sistemas** (`src/systems/`, `src/behaviors/`): nós do Godot que executam as regras do domínio e publicam sinais no barramento de eventos (`enemy_killed`, `level_up`, `collectible_dropped`).
3. **Domínio** (`src/domain/`): regras puras (XP, sorteio, dano, drops, economia do hangar). As classes não herdam de `Node` e são testáveis em modo headless. A escolha entre GUT e gdUnit4 está em aberto.
4. **Dados** (`data/`): JSON validado por schema (`data/schemas/`) no carregamento e na CI. Dado inválido ou referência inexistente quebra o build.

A **Plataforma** (`src/platform/`) reúne save com migração de versão, entrada e Steamworks.

Restrições que atravessam as camadas:

- Conteúdo novo (inimigo, upgrade, fase) deve ser só um arquivo de dados, combinando componentes existentes de movimento, tiro e ambiente.
- Todo sorteio usa o RNG com seed da run; uma seed precisa reproduzir a run, e os testes de simulação com bots dependem disso.
- Projéteis, inimigos e itens usam pool de objetos. A meta é 60 FPS no Steam Deck com 300 inimigos e 1.000 projéteis.
- Magenta e laranja brilhantes com borda branca são reservados aos projéteis inimigos; não os use no cenário nem nos tiros do jogador.

Os testes se dividem em `tests/domain/`, `tests/systems/` (cenas pequenas em headless) e `tests/simulation/` (milhares de runs com seed fixa, verificando faixas de balanceamento), além da validação dos dados.
