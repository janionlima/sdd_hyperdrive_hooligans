# Plano de Implementação: Nave do jogador e pool de projéteis

**Spec**: [spec.md](./spec.md) (aprovada em 2026-12-23) | **Data**: 2026-12-23 | **Branch**: `main`

**Status**: Aprovado em 2026-12-23

## Resumo

A primeira fatia jogável: nave, tiro automático e dano, sobre regras puras no domínio. Os projéteis vivem em
listas compactas e são desenhados por um único `MultiMesh`. O jogo passa a validar os dados que carrega, com
as mesmas regras da ferramenta em Python. Um teste de carga mede 1.000 projéteis. As decisões e medições
estão em [research.md](./research.md).

## Contexto Técnico

**Linguagens**: GDScript (jogo e testes do jogo); Python 3.12 ou superior (ferramentas)

**Dependências**: as da spec 001; nenhuma nova

**Armazenamento**: arquivos JSON em `data/`

**Testes**: gdUnit4 em modo headless; pytest para as ferramentas; teste de carga próprio

**Plataformas**: Windows e Linux; o Steam Deck é medido depois

**Tipo de projeto**: jogo desktop com ferramentas de linha de comando

**Metas**: 99% dos quadros em até 1/120 s no PC de referência, com 1.000 projéteis. O protótipo ficou em
2,05 ms no p99, contra o limite de 8,33 ms

**Restrições**: domínio sem `Node` e sem acesso a arquivos; nenhum valor de balanceamento no código

**Escala**: 1.000 projéteis ativos; 3 schemas e 3 dados novos

## Verificação da Constituição

*Conferida antes da pesquisa e de novo depois do desenho.*

| Princípio | Situação | Como o plano atende |
| --- | --- | --- |
| I. Spec antes de código | ✅ | Tudo deriva das RN-002-01 a 31. Os protótipos da pesquisa são descartáveis e não entram no jogo |
| II. Camadas | ✅ | Regras no Domínio; nós em Sistemas; desenho na Apresentação, que reage a sinais e só lê o estado |
| III. Orientado a dados | ✅ | Três schemas; a validação no carregamento, adiada na 001, entra aqui para os tipos que o jogo carrega |
| IV. Domínio sem engine | ✅ | Classes `RefCounted`, com o tempo recebido por parâmetro |
| V. Teste por critério | ⚠️ Justificado | Todo critério tem teste automatizado; o do Steam Deck só pode rodar depois; ver "Complexidade" |
| VI. Determinismo | ✅ | Nenhum sorteio nesta spec; passo fixo de simulação |
| VII. Desempenho | ⚠️ Justificado | Pool e teste de carga automático; falta a medição no aparelho; ver "Complexidade" |
| VIII. Legibilidade | ✅ | Paleta única, com teste que recusa a família reservada; tiros semitransparentes |
| Restrições técnicas | ✅ | Resolução lógica de 1920×1080, teclado e controle |

Resultado: sem violação não justificada.

## Estrutura do Projeto

### Documentação

```text
specs/002-nave-pool-projeteis/
├── spec.md  plan.md  research.md  data-model.md  quickstart.md
├── checklists/requirements.md
├── contracts/
│   ├── validacao.md         # validação no carregamento e paridade
│   ├── eventos.md           # sinais e ações de entrada
│   └── carga.md             # teste de carga
└── tasks.md                 # criado por /speckit-tasks
```

### Código

```text
project.godot                      # ações de entrada, autoload Events, aspect="keep"
data/
├── schemas/ship.json  weapon.json  projectile.json
└── ships/nave_inicial.json  weapons/laser_pulsante.json  projectiles/pulso_laser.json
src/
├── domain/
│   ├── hull.gd                    # dano e invulnerabilidade
│   ├── movement.gd                # 8 direções, combinação e limites da área
│   ├── fire_timer.gd              # cadência
│   ├── shot_pattern.gd            # alturas dos projéteis de um disparo
│   └── data/
│       ├── strict_json.gd         # leitor estrito
│       ├── schema_validator.gd    # subconjunto de JSON Schema
│       └── data_catalog.gd        # itens, ids, referências; recebe textos, não arquivos
├── systems/
│   ├── events.gd                  # barramento (autoload)
│   ├── data_files.gd              # lê data/ e entrega os textos ao catálogo
│   ├── run.gd                     # avança nave, projéteis e arma, nessa ordem
│   ├── ship.gd  weapon.gd  projectile_system.gd
│   └── debug_damage.gd
├── platform/player_input.gd       # lê as ações e trata a desconexão
└── presentation/
    ├── main.tscn  main.gd         # carrega os dados e monta a partida ou a tela de erro
    ├── palette.gd                 # cores e família reservada
    ├── ship_view.gd  projectile_view.gd  background.gd
    └── data_error_screen.gd
tests/
├── domain/                        # um arquivo por classe do domínio
├── systems/                       # nave, arma, pool, entrada, partida, apresentação
├── load/projectile_load.tscn .gd  # teste de carga
└── fixtures/paridade_validacao.json
tools/
├── carga.py                       # roda e avalia o teste de carga
├── verificar.py                   # nova etapa `carga`
├── validar_dados.py               # passa a recusar números infinitos
└── tests/test_paridade.py  test_carga.py
.github/workflows/verificacao.yml  # novo passo `carga`
```

**Decisão de estrutura**: segue o GDD. As pastas `data/ships` e `data/projectiles` são novas. `tests/load/`
fica fora das pastas de testes comuns porque mede, em vez de conferir uma regra isolada.

## Desenho

**Início**: `main.gd` pede os textos a `DataFiles` e os entrega ao `DataCatalog`. Com problemas, mostra a tela de
erro e os registra no log; a partida não é criada. Sem problemas, cria a `Run` com a nave `nave_inicial` e a
sua arma, e liga as visões.

**Passo da partida**: `Run.advance(delta)`, chamado por `_physics_process`, é o único ponto que move o tempo.
Ordem fixa: mover a nave, atualizar o casco, avançar os projéteis e disparar. Os testes chamam o mesmo método
com passos diferentes, sem esperar tempo real.

**Movimento**: `PlayerInput` lê os três grupos de ações; `Movement` converte cada um em uma das 8 direções,
combina-os e limita a posição à área de jogo, descontada metade do tamanho da nave. A zona neutra é uma
configuração de entrada, não balanceamento.

**Dano**: `Hull.take_damage` devolve se o dano foi ignorado, sofrido ou fatal. `Ship` traduz o resultado em
sinais. O comando de depuração chama o mesmo `Ship.take_damage` que as colisões da 003 usarão, e mostra o
casco resultante na tela e no log.

**Tiro**: `FireTimer.advance` devolve o atraso de cada disparo devido no passo; `ShotPattern` dá as alturas;
`ProjectileSystem.spawn` recebe posição, velocidade, raio, dano e tipo. O projétil nasce avançado pelo atraso.

**Pool**: ver D1 em [research.md](./research.md). A capacidade inicial é um número de engenharia, com espaço para os
1.000 da meta; se faltar, dobra. O sistema não supõe quem atirou, então a 003 pode criar outra instância para
os inimigos.

**Desenho provisório**: polígonos para a nave e o fundo; círculo na `MultiMesh`. A nave pisca alternando a
transparência; o ponto da hitbox é um nó à parte, que não pisca.

**Paleta**: `palette.gd` reúne as cores e a definição da família reservada por faixas de matiz, saturação e
brilho. O teste percorre as cores realmente usadas pelas visões.

## Cobertura das Regras

| Regra | Onde se verifica |
| --- | --- |
| RN-002-01, 03 | gdUnit4: `Movement` no domínio; `PlayerInput` com eventos simulados, inclusive desconexão |
| RN-002-02, 04 | gdUnit4: `Movement` e `Run`, com três tamanhos de passo |
| RN-002-05 | gdUnit4: área visível em três proporções de janela |
| RN-002-06 a 09 | gdUnit4: `Hull` no domínio |
| RN-002-10, 12, 30, 31 | gdUnit4: propriedades das visões ao longo do tempo |
| RN-002-11 | gdUnit4: todas as naves de `data/ships/`; posição da hitbox com a nave em movimento |
| RN-002-13, 14 | gdUnit4: `Run`, contando os sinais |
| RN-002-15 a 19 | gdUnit4: `FireTimer`, `ShotPattern` e `Run` |
| RN-002-20 a 23 | gdUnit4: `ProjectileSystem`, pela capacidade e pelos ativos |
| RN-002-24 | `tools/carga.py`; etapa `carga` contra regressões; pytest com relatórios que passam e que falham |
| RN-002-25 | Etapa `dados`; pytest com amostras inválidas dos três tipos |
| RN-002-26 | Lista de paridade em pytest e gdUnit4; gdUnit4: a partida não é criada com dado inválido |
| RN-002-27, 28 | gdUnit4: `DebugDamage` ligado e desligado |
| RN-002-29 | gdUnit4: transparência da visão de projéteis |

O modo headless não gera imagem. Os testes visuais conferem as propriedades usadas no desenho, e o resultado na
tela é conferido pelo [quickstart.md](./quickstart.md).

## Riscos

| Risco | Mitigação |
| --- | --- |
| As duas validações divergirem com o tempo | Lista de paridade única; palavra-chave desconhecida é recusada pelo jogo |
| O Steam Deck não atingir a meta apesar da folga | Pendência registrada para o portão da etapa 2; o protótipo usou cerca de 1/4 do limite do PC |
| Colisões da 003 custarem mais por não haver nós | A forma com nós também cumpre o limite; a 003 mede antes de escolher |
| Teste de carga oscilar no GitHub | Limite largo na etapa automática; a medição exigente fica no PC |
| Hook de pre-push mais lento | A etapa `carga` deve somar poucos segundos; medir na implementação |
| Desconexão do controle não reproduzida por teste | O teste emite o sinal; o cenário 4 do quickstart usa um controle real |
| Exportação futura não incluir os JSON | Fora desta spec; registrar o filtro `data/*` quando houver exportação |

## Complexidade

| Desvio | Por que é necessário | Alternativa mais simples rejeitada |
| --- | --- | --- |
| Validador e leitor de JSON próprios em GDScript | O princípio III exige validar no carregamento, e o `JSON` do Godot aceita entradas que a 001 recusa | Confiar só na validação do build: contraria a RN-002-26 |
| Critério do Steam Deck pendente após a conclusão | Não há aparelho disponível; decisão registrada na spec | Bloquear a spec por tempo indeterminado |
| Projéteis sem um nó para cada um | Metade do tempo por quadro, com inimigos e efeitos ainda por vir | Um nó por projétil: cumpre o limite hoje, mas consome a folga |
