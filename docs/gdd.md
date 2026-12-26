# Hyperdrive Hooligans — Documento de arquitetura (SDD)

Dec 16, 2026 · @Janio

## Visão geral

Hyperdrive Hooligans (título de trabalho) é um shmup de rolagem lateral com o loop de um survivors-like: a nave atira sozinha, o jogador só se move e decide os upgrades. Cada run atravessa 9 fases, da cidade até um planeta de lava, e termina na vitória ou na destruição da nave. Hyperdrive Cells, colecionáveis raros obtidos na run, melhoram a nave de forma permanente no hangar, entre uma run e outra.

**Pilares de design**

- **Caos legível:** a tela pode ter centenas de projéteis, mas o jogador sempre distingue o que o fere.
- **Escolhas rápidas e significativas:** a cada nível, 3 opções de upgrade e nenhuma resposta óbvia.
- **Toda run rende algo:** mesmo uma derrota rápida traz Hyperdrive Cells ou avanço em conquistas.
- **Humor cartunizado:** inimigos expressivos, chefes exagerados e cores saturadas.

**Decisões de gênero**

- **Tiro automático:** a arma principal dispara sozinha, como no Vampire Survivors. O jogador controla movimento e uma habilidade especial com recarga.
- **Rolagem lateral:** a nave fica livre na tela, os inimigos entram pela direita e o cenário corre para a esquerda.
- **Escopo de Steam:** PC (Windows, Linux e Steam Deck), controle e teclado, sessões de 30 a 40 minutos por run completa. Apenas single-player: modo cooperativo fica fora do escopo atual.

**Inspirações**

| Jogo | O que inspira |
| --- | --- |
| Parodius | Tom paródico e inimigos cartunescos num shmup clássico |
| Fantasy Zone | Paleta saturada e loja de melhorias entre fases |
| Gradius | Drones de apoio (Options) e evolução de armas |
| R-Type | Inimigos biomecânicos e fases dentro de naves gigantes |
| Vampire Survivors | Loop de XP, escolha entre upgrades e evoluções de armas |
| Brotato | Runs curtas, builds variadas e meta-progressão leve |

## Metodologia SDD

Nenhuma linha de código entra no projeto sem uma spec aprovada que a justifique, e todo critério de aceitação vira um teste automatizado. A spec é a fonte da verdade: se o jogo e a spec divergem, corrige-se um dos dois de forma explícita, nunca em silêncio.

**Ciclo de uma spec**

1. Especificar (`spec.md`)
2. Revisar e aprovar (aprovação humana) — se houver ajustes, volta ao passo 1
3. Planejar (`plan.md`)
4. Quebrar em tarefas (`tasks.md`)
5. Implementar, com testes primeiro
6. Critérios passam? Sim: spec concluída, segue para a próxima. Não: corrigir e voltar ao passo 5

A spec volta ao autor enquanto houver ajustes; depois de aprovada, só fecha quando os testes dos critérios passam.

**Artefatos e onde vivem**

| Artefato | Caminho | Conteúdo |
| --- | --- | --- |
| Constituição | `.specify/memory/constitution.md` | Princípios imutáveis: arquitetura em camadas, conteúdo em dados, testes obrigatórios, RNG com seed |
| Glossário | `specs/glossary.md` | Termos do domínio (run, onda, upgrade, evolução, colecionável) com significado único |
| Spec de feature | `specs/NNN-nome/spec.md` | O quê e por quê: histórias, regras de negócio, critérios de aceitação, fora de escopo |
| Plano técnico | `specs/NNN-nome/plan.md` | Como: módulos afetados, dados novos, sinais, riscos |
| Tarefas | `specs/NNN-nome/tasks.md` | Lista ordenada e pequena, cada tarefa ligada a regras da spec |
| Schemas de dados | `data/schemas/*.json` | Formato validado de inimigos, armas, upgrades, fases e colecionáveis |

**Modelo de spec**

1. **Contexto:** problema e objetivo do jogador.
2. **Histórias:** “Como piloto, quero… para…”.
3. **Regras de negócio:** numeradas (`RN-012-03`), uma regra por linha, com valores em tabela de dados quando forem ajustáveis.
4. **Critérios de aceitação:** formato Dado/Quando/Então, cada um citando a regra que verifica.
5. **Dados afetados:** schemas criados ou alterados.
6. **Fora de escopo:** o que esta spec deliberadamente não cobre.
7. **Questões em aberto:** decisões pendentes que bloqueiam a aprovação.

**Convenções**

- Specs pequenas: uma feature cabe em uma a três semanas de trabalho solo.
- Valores de balanceamento nunca ficam no código nem no texto da spec, só em arquivos de dados. A spec define a regra (“o dano escala com o nível”), o dado define o número.
- Commits e testes citam o ID da regra (`RN-012-03`), o que dá rastreabilidade da spec ao teste.
- Ferramentas como o GitHub Spec Kit ou um agente de código podem gerar plano e tarefas a partir da spec, mas a aprovação de cada etapa é humana.

**Exemplo de critério de aceitação**

```
RN-004-02 — Ao subir de nível, o jogo pausa e oferece 3 upgrades distintos.
Dado que o piloto tem 95/100 de XP no nível 3
Quando destrói um inimigo que vale 10 XP
Então o nível passa a 4, o XP excedente (5) é mantido
E a tela de escolha mostra 3 upgrades distintos elegíveis
E o tempo de jogo fica pausado até a escolha
```

## Loops de jogo

O jogo tem três loops aninhados: o combate de segundos, a progressão dentro da run e a meta-progressão no hangar entre runs.

**Loop de combate (segundos)**

1. Desviar de projéteis e corpos inimigos.
2. Posicionar a nave para que o tiro automático acerte.
3. Usar a habilidade especial quando a tela aperta.
4. Coletar itens que caíram (cura e Hyperdrive Cells).

**Loop da run (minutos)**

1. Cada inimigo destruído credita XP na hora, com valor definido no dado do inimigo. O XP vale só para a run atual e zera quando ela termina.
2. A barra de XP enche, a nave sobe de nível e o jogo pausa.
3. O jogador escolhe 1 entre 3 upgrades sorteados: arma nova, melhoria de arma ou atributo passivo.
4. Combinações específicas (arma no nível máximo + passivo certo) liberam uma evolução ao derrotar um chefe.
5. Cada fase dura de 3 a 4 minutos de ondas e termina com um chefe. Vencer leva à próxima fase, mantendo a build.
6. Em qualquer momento, inimigos e chefes têm chance de soltar um colecionável raro.
7. A run acaba na vitória sobre o chefe final ou quando o casco chega a zero sem cargas do Reator de Emergência.

**Meta-loop (entre runs)**

1. Tela de resultados: fases alcançadas, inimigos destruídos, colecionáveis obtidos.
2. No hangar, colecionáveis compram melhorias permanentes da nave e desbloqueiam conteúdo.
3. Desbloqueios ampliam o sorteio de upgrades (novas armas e passivos entram no conjunto).
4. Nova run começa na fase 1, com a nave um pouco mais forte e mais opções.

Colecionáveis são mantidos mesmo na derrota. Isso sustenta o pilar “toda run rende algo” e é a principal alavanca contra frustração.

## Arquitetura técnica

A engine proposta é o Godot 4 com GDScript, organizada em cinco camadas em que as regras do jogo ficam separadas da engine e podem ser testadas sem abrir uma cena. Godot é gratuito, exporta para Windows, Linux e Steam Deck, e tem integração com a Steam pelo plugin GodotSteam.

**Camadas**

Apresentação · Sprites, animações, efeitos, HUD, menus e áudio · Só escuta sinais: nunca altera o estado do jogo\
Sistemas de jogo · Nós do Godot: nave, armas, projéteis, spawner, coleta, chefes · Executam as regras do domínio e publicam sinais\
Domínio · Regras puras, sem engine: XP, sorteio, dano, drops, economia do hangar · Testado em modo headless, um teste por critério de aceitação\
Dados · JSON com schema: inimigos, armas, upgrades, fases, colecionáveis · Valores de balanceamento vivem só aqui\
Plataforma · Save e migração · Entrada e configurações · Steamworks · (conquistas, nuvem)\
escuta sinais\
executa as regras\
lê as definições

Cada seta aponta de quem depende para quem é usado; nada aponta para cima, então trocar a arte ou a engine não toca nas regras.

**Princípios técnicos**

- **Orientado a dados:** adicionar um inimigo ou upgrade é criar um arquivo de dados, sem código novo, desde que use comportamentos existentes.
- **Domínio sem engine:** classes de domínio não herdam de `Node`. São testadas com GUT ou gdUnit4 em modo headless.
- **Barramento de eventos:** sistemas publicam sinais (`enemy_killed`, `level_up`, `collectible_dropped`) e a apresentação apenas escuta. Nada na apresentação altera o estado do jogo.
- **RNG com seed por run:** todo sorteio usa um gerador semeado. Uma seed reproduz a run, o que serve para depurar bugs e simular balanceamento.
- **Pool de objetos:** projéteis, inimigos e itens são reaproveitados, sem criar e destruir nós a cada quadro.
- **Comportamentos componíveis:** movimento e padrão de tiro dos inimigos são componentes (`linha_reta`, `senoide`, `persegue`, `rajada_radial`) combinados no dado do inimigo.

**Módulos (pastas)**

```
src/
  domain/      xp, upgrades, damage, loot, meta_economy
  systems/     player, weapons, projectiles, spawner, pickups, bosses
  behaviors/   movement/*, firing/*
  presentation/ hud, menus, vfx, audio
  platform/    save, input, steam
data/
  schemas/  enemies/  weapons/  upgrades/  stages/  collectibles/
specs/
tests/
  domain/  systems/  simulation/
```

**Metas de desempenho**

- 60 quadros por segundo no Steam Deck com 300 inimigos e 1.000 projéteis na tela.
- Resolução lógica de 1920×1080, escalada para outras telas.

## Sistemas centrais

Os dez sistemas abaixo formam o núcleo do jogo, e cada um nasce de uma spec própria. Os valores citados são pontos de partida e vivem nos arquivos de dados.

| Sistema | Responsabilidade | Regras principais |
| --- | --- | --- |
| Nave | Movimento, casco, hitbox, invulnerabilidade | Hitbox menor que o sprite (estilo shmup clássico); 1 s de invulnerabilidade após dano; casco base de 100 pontos |
| Armas | Disparo automático e evolução | Até 6 armas e 6 passivos por run; cada arma tem 8 níveis; evolução exige arma no nível 8 + passivo específico |
| Habilidade especial | Bomba ou escudo com recarga | Uma por nave; limpa projéteis inimigos na área; recarga definida no dado |
| Inimigos | Vida, comportamento, recompensa | Comportamentos componíveis de movimento e tiro; XP e chance de drop definidos por tipo |
| Spawner de ondas | Quem aparece, quando e onde | Ondas roteirizadas por tempo dentro da fase, com intensidade crescente; elites em momentos fixos |
| XP e níveis | Curva de progressão na run | XP creditado no abate de cada inimigo e zerado ao fim da run; XP para o próximo nível = base × nível^expoente; excedente é mantido; múltiplos níveis viram escolhas em sequência |
| Upgrades | Sorteio de 3 opções | Opções distintas e elegíveis; peso por raridade; 1 rerrolagem e 1 banimento por run, ampliáveis no hangar |
| Coleta | Cura, Hyperdrive Cells e outros itens | Raio de ímã atrai os itens; Hyperdrive Cells brilham e têm som próprio para não passarem despercebidos |
| Colecionáveis e hangar | Hyperdrive Cells (moeda rara) e melhorias permanentes | Chance de drop baixa por inimigo, garantida em chefes; mantidos na derrota; gastos em árvore de melhorias |
| Chefes | Encontro no fim de cada fase | Padrões em fases de vida (100%, 66%, 33%); barra de vida visível; sempre soltam colecionável |

**Tipos de upgrade no sorteio**

- **Arma nova:** adiciona uma arma (ex.: laser, mísseis teleguiados, drone orbital ao estilo Option).
- **Melhoria de arma:** sobe um nível de uma arma já equipada.
- **Passivo:** atributo da nave (cadência, dano, velocidade, raio do ímã, casco máximo, regeneração).
- **Cura ou bônus:** aparece só quando não há 3 opções elegíveis.

**Melhorias do hangar (exemplos)**

- Casco inicial maior, cadência base maior, raio do ímã maior.
- Rerrolagens e banimentos extras por run.
- Naves novas não se compram no hangar: vêm de conquistas (ver abaixo).
- Desbloqueio de armas e passivos que passam a entrar no sorteio.

**Vidas extras: Reator de Emergência**

Vidas extras são um aprimoramento comprado no hangar, no modelo do Desafio da Morte de Hades. A nave começa sem nenhuma, e cada nível do Reator de Emergência adiciona uma carga por run.

- Até 3 cargas, compradas com Hyperdrive Cells em níveis de custo crescente.
- Quando o casco chega a zero e há carga disponível, a nave volta com 50% do casco, 2 s de invulnerabilidade e uma onda de choque que limpa os projéteis inimigos da tela.
- Durante a run, uma carga gasta só volta pelo upgrade bônus Recarga de Emergência (abaixo); na run seguinte, todas voltam completas.
- A run só termina quando o casco chega a zero sem cargas restantes.
- O HUD mostra as cargas disponíveis ao lado da barra de casco.

**Recarga de Emergência (upgrade bônus raro)**

- Pode aparecer apenas na escolha de upgrade que segue a derrota de um chefe marcado como desafiador no dado da fase (chefes das fases 3, 6 e 8).
- Entra no sorteio só se o jogador tiver gastado ao menos uma carga; nunca passa do máximo comprado no hangar.
- Ocupa uma das 3 opções, com destaque visual de raridade, e restaura 1 carga.
- Chance inicial de 5% após o chefe da fase 3, 10% após o da fase 6 e 15% após o da fase 8, guardada no dado de cada chefe para ajuste por balanceamento.

**Naves jogáveis e conquistas**

O jogador começa com uma única nave. As demais são desbloqueadas por conquistas internas do jogo, espelhadas como conquistas da Steam. Cada nave tem arma inicial, habilidade especial e atributos próprios.

| Nave | Como desbloquear |
| --- | --- |
| Nave inicial | Disponível desde o começo |
| Nave de elite | Concluir uma run completa (as 9 fases) sem usar nenhuma carga do Reator de Emergência |
| Demais naves | Conquistas a definir (ex.: derrotar um chefe específico, evoluir uma arma, juntar um total de Hyperdrive Cells) |

- Conquistas são dados: condição, recompensa e texto ficam em `data/achievements/`, e o domínio avalia as condições ao fim de cada run.
- Uma conquista desbloqueada vale para sempre e fica no save do perfil.

## Modelo de dados

Todo conteúdo do jogo é um arquivo JSON validado por schema no carregamento e na integração contínua. Um dado inválido quebra o build, nunca a run do jogador. Os exemplos abaixo mostram a forma esperada de cada entidade.

**Inimigo**

```json
{
  "id": "drone_bolha",
  "nome": "Drone Bolha",
  "vida": 12,
  "dano_contato": 10,
  "xp": 3,
  "chance_colecionavel": 0.002,
  "movimento": { "tipo": "senoide", "velocidade": 180, "amplitude": 60 },
  "tiro": { "tipo": "mira_jogador", "intervalo_s": 2.5, "projetil": "bolinha_lenta" },
  "sprite": "enemies/drone_bolha"
}
```

**Arma**

```json
{
  "id": "laser_pulsante",
  "nivel_max": 8,
  "niveis": [
    { "dano": 8, "cadencia_s": 0.4, "projeteis": 1 },
    { "dano": 10, "cadencia_s": 0.37, "projeteis": 1 }
  ],
  "evolucao": { "requer_passivo": "cristal_foco", "vira": "laser_supernova" }
}
```

**Upgrade (passivo)**

```json
{
  "id": "cristal_foco",
  "tipo": "passivo",
  "raridade": "comum",
  "peso": 10,
  "nivel_max": 5,
  "efeito": { "atributo": "dano_mult", "por_nivel": 0.1 },
  "desbloqueio": "inicial"
}
```

**Fase**

```json
{
  "id": "f01_cidade",
  "ordem": 1,
  "duracao_s": 210,
  "rolagem": { "velocidade": 120, "camadas_parallax": 4 },
  "ondas": [
    { "t": 0, "inimigo": "drone_bolha", "qtd": 8, "formacao": "fila", "entrada": "direita" },
    { "t": 45, "inimigo": "helicoptero_pato", "qtd": 3, "formacao": "v", "entrada": "direita" }
  ],
  "chefe": "zepelim_magnata",
  "musica": "f01_cidade"
}
```

**Colecionável e melhoria do hangar**

```json
{
  "colecionavel": { "id": "hyperdrive_cell", "raridade": "raro", "valor": 1 },
  "melhoria_hangar": {
    "id": "casco_reforcado",
    "niveis": [ { "custo": 3, "efeito": { "casco_max": 10 } }, { "custo": 6, "efeito": { "casco_max": 20 } } ],
    "requer": null
  }
}
```

**Estado salvo (perfil do jogador)**

- Saldo de colecionáveis, níveis comprados no hangar, desbloqueios, recordes por fase e estatísticas.
- Versão do formato de save, com migração especificada a cada mudança.

## Campanha

A campanha segue uma escalada única: a nave repele uma invasão sobre a cidade, persegue a frota pelo espaço, destrói a nave-mãe por dentro e termina no planeta de lava de onde a invasão partiu. A rota é fixa: toda run cruza as 9 fases nessa ordem, de uma vez, sem pontos de partida intermediários. Rotas alternativas ficam reservadas para DLCs ou expansões. Cada fase introduz um inimigo novo e uma mecânica de ambiente, sempre como componente de dados reaproveitável.

| # | Fase | Inimigos típicos | Mecânica de ambiente | Chefe (provisório) |
| --- | --- | --- | --- | --- |
| 1 | Céus da cidade | Drones, helicópteros invasores, robozinhos voadores | Nenhuma: fase de aprendizado | Zepelim de guerra com canhões nos balões |
| 2 | Atmosfera terrestre | Caças em formação, águias-robô | Nuvens que escondem inimigos | Avião-fortaleza que lança caças |
| 3 | Órbita com vista da Lua | Satélites hostis, minas orbitais | Detritos de satélites que atravessam a tela | Estação espacial convertida em arma |
| 4 | Espaço profundo | Monstros espaciais, águas-vivas cósmicas | Escuridão parcial: só a área perto da nave fica clara | Lula cósmica gigante |
| 5 | Chuva de meteoros | Mineradores robôs, vermes de rocha | Meteoros destrutíveis que dão XP | Meteoro-golem que se fragmenta |
| 6 | Hiperespaço | Naves-fantasma, aberrações de luz | Rolagem muito rápida e portais que teleportam projéteis | Serpente de energia |
| 7 | Buraco negro | Aberrações distorcidas, ecos de inimigos | Gravidade que puxa a nave e os projéteis para um ponto | Entidade do horizonte de eventos |
| 8 | Interior da nave-mãe | Torretas, robôs de segurança, tentáculos biomecânicos | Corredores estreitos e paredes que colidem | Núcleo da nave-mãe |
| 9 | Planeta de lava | Salamandras de fogo, máquinas de guerra | Jatos de lava em pontos marcados antes de subir | Imperador invasor em armadura vulcânica |

**Curva de dificuldade**

- Fases 1 a 3 ensinam: poucos projéteis inimigos, foco em quantidade de inimigos.
- Fases 4 a 6 testam a build: inimigos mais resistentes e mecânicas de ambiente ativas.
- Fases 7 a 9 exigem build completa: evoluções esperadas e padrões densos de projéteis.

**Regras de conteúdo**

- Cada fase tem ao menos 2 inimigos exclusivos e reaproveita até 3 inimigos de fases anteriores com nova cor ou atributo.
- Cada mecânica de ambiente é um componente com spec própria e pode ser desligada por dado para testes.

## Direção de arte e áudio

O visual é cartoon 2D plano, com contorno grosso e cores saturadas, na linha de Parodius e Fantasy Zone modernizados. A regra que vence qualquer escolha estética é a legibilidade: projéteis inimigos têm de se destacar de tudo o mais.

**Regras visuais (especificáveis e testáveis)**

- Projéteis inimigos usam uma família de cor reservada (magenta e laranja brilhantes com borda branca), proibida no cenário e nos tiros do jogador.
- Tiros do jogador são semitransparentes, para não esconder projéteis inimigos.
- Cenário com saturação e contraste menores que os personagens; 3 a 4 camadas de parallax.
- Hitbox da nave mostrada como um ponto brilhante no centro do sprite.
- Inimigos têm olhos ou “rosto”: até máquinas e meteoros ganham expressão, o que dá o tom cartunizado.

**Orçamento de assets (versão 1.0)**

| Tipo | Quantidade estimada |
| --- | --- |
| Naves jogáveis | 3 a 4, com 3 quadros de inclinação cada |
| Inimigos comuns | 25 a 30 sprites, 2 a 4 quadros de animação |
| Chefes | 9, montados em partes articuladas (reduz animação quadro a quadro) |
| Cenários | 9 conjuntos de 3 a 4 camadas de parallax |
| Ícones de armas e upgrades | 40 a 50 |
| Efeitos | Explosões, coleta, nível, dano; reaproveitados com troca de cor |

**Estratégias para reduzir esforço**

- Variações de inimigos por troca de paleta via shader, sem desenhar de novo.
- Chefes como bonecos articulados (partes rotacionando por código), não animação quadro a quadro.
- Protótipo inteiro com formas geométricas coloridas; a arte final entra só depois que a fase está divertida.

**Áudio**

- Uma faixa por fase, mais chefe, menu e hangar: synth-pop e chiptune com melodia marcante.
- Limite de sons simultâneos por categoria, para que centenas de tiros não virem ruído.
- Sons exclusivos e bem distintos para: dano no casco, nível alcançado e colecionável raro.

## Roadmap de specs

O desenvolvimento avança em 6 etapas, e cada uma termina num portão verificável antes da próxima começar. A numeração das specs segue a ordem de implementação.

0 · Fundação · Constituição, glossário, pipeline de testes e validação de dados · Specs 000 constituição · 001 projeto base e integração contínua\
Portão: a integração contínua roda testes de dados e de domínio\
1 · Núcleo jogável · Nave, tiro automático, um inimigo, XP e escolha entre 3 upgrades · Specs 002 nave e pool de projéteis · 003 inimigos e comportamentos · 004 XP e níveis · 005 sorteio de upgrades\
Portão: 5 minutos jogáveis e divertidos, ainda com formas geométricas\
2 · Fatia vertical · Fase 1 completa com chefe, 6 armas, 10 passivos e arte final · Specs 006 spawner de ondas · 007 chefes · 008 armas e evoluções · 009 HUD e menus\
Portão decisivo: em playtest externo, jogadores pedem mais uma run. Também exige a medição pendente da spec 002 no Steam Deck: 1.000 projéteis a 60 quadros por segundo, com `uv run python tools/carga.py --fps 60` (RN-002-24)\
3 · Meta-progressão · Colecionáveis raros, hangar, save e desbloqueios · Specs 010 colecionáveis · 011 hangar · 012 save e migração de versão\
Portão: toda derrota rende progresso visível no hangar\
4 · Conteúdo · Fases 2 a 9, mecânicas de ambiente, chefes e naves jogáveis · Specs 013 a 021: uma por fase · 022 naves jogáveis e conquistas\
Portão: run completa sem erros e simulação de balanceamento dentro da faixa\
5 · Lançamento na Steam · Steamworks, conquistas, salvamento na nuvem, demo e página da loja · Specs 023 integração Steam · 024 demo para o Steam Next Fest · 025 opções e acessibilidade

O portão da fatia vertical é o mais importante: se a fase 1 não divertir, o problema está no núcleo, e produzir mais conteúdo não o resolve.

## Qualidade, riscos e questões em aberto

A qualidade se apoia em quatro níveis de teste, do mais barato ao mais caro, e o domínio deve ter cobertura quase total porque é onde as specs são mais precisas.

**Níveis de teste**

| Nível | O que verifica | Exemplo |
| --- | --- | --- |
| Dados | Todo JSON passa no schema e as referências existem | Fase aponta para um chefe que não existe → build falha |
| Domínio | Regras puras, sem engine, uma por critério de aceitação | Sorteio nunca oferece upgrade repetido nem no nível máximo |
| Sistemas | Cenas pequenas em modo headless | Inimigo destruído emite `enemy_killed` e credita a quantidade certa de XP |
| Simulação | Milhares de runs com bot e seed fixa | Mediana de nível ao fim da fase 3 fica entre 12 e 16 |

Os testes de simulação substituem parte do playtest de balanceamento: a spec define a faixa desejada e o teste falha quando uma mudança de dados a quebra.

**Definição de pronto de uma spec**

- [ ] Todos os critérios de aceitação têm teste automatizado que passa
- [ ] Dados novos validados por schema
- [ ] Nenhuma regra implementada que não esteja na spec
- [ ] Jogado manualmente por 10 minutos sem erro
- [ ] Spec atualizada com o que mudou durante a implementação

**Riscos**

| Risco | Impacto | Mitigação |
| --- | --- | --- |
| “Diversão” não é especificável | Jogo correto pela spec, mas sem graça | Protótipos curtos fora do fluxo SDD (spikes descartáveis) antes de escrever a spec definitiva |
| Specs grandes demais | Ciclos longos, retrabalho | Limite de 1 a 3 semanas por spec; quebrar por sistema |
| Desempenho com muitos projéteis | Queda de quadros no Steam Deck | Pool de objetos desde a spec 002; teste de carga automático |
| Escopo de arte | 9 fases e 9 chefes para uma pessoa | Arte final só após jogabilidade validada; troca de paleta; chefes articulados |
| Balanceamento | Builds quebradas ou inúteis | Simulação com bots e valores só em dados |

**Questões em aberto**

Nenhuma no momento: todas as decisões levantadas até aqui foram tomadas e estão registradas nas seções acima.
