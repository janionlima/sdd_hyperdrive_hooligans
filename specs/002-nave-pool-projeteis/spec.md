# Especificação da Feature: Nave do jogador e pool de projéteis

**Spec**: `002-nave-pool-projeteis`

**Criada em**: 2026-12-23

**Status**: Aprovada em 2026-12-23 (atualizada em 2026-12-25, ao fim da implementação)

**Entrada**: Descrição do usuário: "Spec 002 — Nave do jogador e pool de projéteis (Etapa 1 do roadmap em docs/gdd.md; base: seções 'Sistemas centrais', 'Modelo de dados', 'Arquitetura técnica' e 'Direção de arte e áudio'). Objetivo: o jogador controla a nave numa tela de rolagem lateral e a arma principal dispara sozinha, com projéteis reaproveitados por pool, sem inimigos ainda. É a primeira fatia jogável do núcleo."

## Contexto *(obrigatório)*

O projeto tem esqueleto e verificação automática, mas ainda não há nada para jogar. Esta feature entrega
a primeira fatia jogável: o piloto move a nave por uma tela de rolagem lateral enquanto a arma dispara
sozinha. Ela também define como a nave sofre dano e é destruída, antes de existirem inimigos.

O reaproveitamento de projéteis (pool) entra já aqui porque a densidade de tela é parte do gênero e a
mudança seria cara depois.

Referências: `docs/gdd.md`, seções "Sistemas centrais" (Nave e Armas), "Modelo de dados", "Arquitetura
técnica" e "Direção de arte e áudio"; constituição, princípios II a V, VII e VIII.

**Contribuição para o portão da etapa 1** (5 minutos jogáveis e divertidos): movimento e tiro, sobre os
quais as specs 003 a 005 acrescentam inimigos, XP e upgrades.

## Clarifications

### Session 2026-12-23

- Q: Sem um Steam Deck disponível, até quando a medição de 1.000 projéteis a 60 quadros por segundo no aparelho pode ficar pendente? → A: A spec pode ser concluída com o teste de carga passando no PC; a medição no Steam Deck fica como pendência registrada, obrigatória até o portão da etapa 2 (fatia vertical).
- Q: Que folga o teste de carga deve exigir no PC para a spec ser concluída? → A: Folga de 2 vezes: 99% dos quadros prontos em até 1/120 de segundo, no PC de desenvolvimento, que serve de ambiente de referência pela semelhança com o Steam Deck.

## Histórias *(obrigatório)*

### História 1 (US1) - Pilotar a nave (Prioridade: P1)

Como piloto, quero mover a nave livremente pela tela, com teclado ou controle, para me posicionar com
precisão.

**Por que esta prioridade**: tudo no jogo depende de a nave existir e responder bem aos comandos.

**Teste independente**: abrir o jogo, mover a nave nas 8 direções com teclado e com controle e encostá-la
nas quatro bordas.

**Regras cobertas**: RN-002-01 a RN-002-05, RN-002-25, RN-002-26, RN-002-30, RN-002-31

---

### História 2 (US2) - Atirar sem apertar nada (Prioridade: P1)

Como piloto, quero que a arma dispare sozinha para me concentrar em posicionar a nave.

**Por que esta prioridade**: o tiro automático define o gênero e, com o movimento, forma a fatia jogável.

**Teste independente**: abrir o jogo sem tocar em nada e ver os tiros saírem para a direita, no ritmo
definido no dado da arma.

**Regras cobertas**: RN-002-15 a RN-002-19, RN-002-29

---

### História 3 (US3) - Sofrer dano e ter uma chance de reagir (Prioridade: P2)

Como piloto, quero perceber quando sou atingido e ficar protegido por um instante para poder sair do
perigo.

**Por que esta prioridade**: a regra só ganha uso pleno com inimigos (spec 003), mas eles dependem dela.

**Teste independente**: usar o comando de depuração para causar dano, ver a nave piscar, confirmar que
novos danos são ignorados enquanto ela pisca e repetir até a nave ser destruída.

**Regras cobertas**: RN-002-06 a RN-002-14, RN-002-27, RN-002-28

---

### História 4 (US4) - Muitos projéteis sem travar (Prioridade: P2)

Como piloto, quero que o jogo continue fluido com a tela cheia de projéteis para nunca ser atingido por
causa de uma engasgada.

**Por que esta prioridade**: a arma inicial sozinha não enche a tela, mas as próximas specs dependem desta
capacidade.

**Teste independente**: rodar o teste de carga com 1.000 projéteis ativos e ler o resultado.

**Regras cobertas**: RN-002-20 a RN-002-24

## Regras de Negócio *(obrigatório)*

**Movimento**

- **RN-002-01**: A nave DEVE se mover em 8 direções, por teclado e por controle, e DEVE parar assim que
  não houver comando de direção.
- **RN-002-02**: A velocidade da nave DEVE ser a definida no seu dado (`velocidade`), igual em todas as
  direções, inclusive nas diagonais, e independente da taxa de quadros.
- **RN-002-03**: Comandos opostos DEVEM se anular. Teclado e controle usados ao mesmo tempo DEVEM se
  combinar em uma única direção, sem ultrapassar a velocidade da nave.
- **RN-002-04**: O desenho da nave DEVE permanecer inteiro dentro da área de jogo. Ao encostar em uma borda,
  a nave DEVE continuar livre para deslizar ao longo dela.
- **RN-002-05**: A área de jogo DEVE ser a mesma em qualquer tela; muda só a escala com que é exibida.

**Casco e dano**

- **RN-002-06**: A nave DEVE começar com o casco no valor máximo definido no seu dado (`casco_max`).
- **RN-002-07**: Ao sofrer dano, o casco DEVE diminuir na quantidade recebida, sem passar de zero.
- **RN-002-08**: Um dano zero ou negativo DEVE ser ignorado: não altera o casco, que assim nunca passa do
  máximo, nem inicia invulnerabilidade.
- **RN-002-09**: Ao sofrer dano sem ser destruída, a nave DEVE ficar invulnerável pelo tempo definido no
  seu dado (`invulnerabilidade_s`). Nesse período, todo dano DEVE ser ignorado, sem reiniciar nem prolongar
  a contagem. Completado o tempo, a nave volta a sofrer dano.
- **RN-002-10**: A nave DEVE piscar durante a invulnerabilidade e só durante ela, terminando visível.
- **RN-002-11**: A nave DEVE ter uma hitbox com o tamanho definido no seu dado (`hitbox_raio`), centrada
  na nave e menor que o desenho dela tanto na largura quanto na altura.
- **RN-002-12**: A hitbox DEVE ser mostrada como um ponto brilhante, do mesmo tamanho e na mesma posição,
  sempre visível enquanto a nave existir, inclusive quando ela pisca.
- **RN-002-13**: Quando o casco chega a zero, o jogo DEVE anunciar que a nave foi destruída, exatamente uma
  vez.
- **RN-002-14**: Uma nave destruída DEVE sair da tela e NÃO DEVE se mover, atirar nem sofrer dano. Os
  projéteis já disparados seguem normalmente.

**Tiro automático**

- **RN-002-15**: A arma inicial, indicada no dado da nave (`arma_inicial`), DEVE disparar para a direita, a
  partir da frente da nave, sem nenhum comando do jogador. O primeiro disparo ocorre assim que o jogo
  começa.
- **RN-002-16**: O intervalo entre disparos DEVE ser o definido no dado da arma (`cadencia_s`). O número de
  disparos em um período NÃO DEVE depender da taxa de quadros.
- **RN-002-17**: O dano e o número de projéteis de cada disparo DEVEM ser os do nível atual da arma no seu
  dado (`dano`, `projeteis`), e cada projétil leva consigo o dano. Nesta spec, a arma está sempre no nível 1.
- **RN-002-18**: Quando um disparo tem mais de um projétil, eles DEVEM sair juntos e paralelos, distribuídos
  na vertical em torno do centro da nave, com a distância definida no dado da arma (`espacamento`).
- **RN-002-19**: O projétil DEVE seguir em linha reta, com a velocidade definida no dado do seu tipo
  (`velocidade`), sem ser afetado pelo movimento da nave nem pela taxa de quadros.

**Pool de projéteis**

- **RN-002-20**: Os projéteis DEVEM ser reaproveitados: havendo um livre no pool, um disparo NÃO DEVE criar
  outro, e nenhum projétil é destruído durante o jogo.
- **RN-002-21**: Um projétil DEVE voltar ao pool quando estiver inteiramente fora da área de jogo, por
  qualquer borda, e não antes.
- **RN-002-22**: Um projétil reaproveitado DEVE se comportar como novo, sem conservar posição, dano, tipo
  ou velocidade do uso anterior.
- **RN-002-23**: Se faltar projétil livre, o pool DEVE crescer para atender o disparo, e os acrescentados
  passam a ser reaproveitados. Nenhum disparo é perdido e nenhum projétil ativo é interrompido.
- **RN-002-24**: O jogo DEVE sustentar 1.000 projéteis ativos a 60 quadros por segundo no Steam Deck,
  verificado por um teste de carga automático. Para concluir esta spec, o teste DEVE passar no PC de
  desenvolvimento com folga de 2 vezes, isto é, com cada quadro pronto na metade do tempo; a medição no
  Steam Deck PODE ficar pendente até o portão da etapa 2, que NÃO DEVE ser
  dado como cumprido sem ela.

**Dados**

- **RN-002-25**: Nave, arma e tipo de projétil DEVEM ser dados com schema próprio. A nave referencia sua
  arma inicial, a arma referencia seu tipo de projétil, e a validação da spec 001 DEVE cobrir os três.
- **RN-002-26**: O jogo DEVE validar os dados que carrega, com as mesmas regras da validação da spec 001. Se
  algum for inválido, a partida NÃO DEVE começar, e o jogo DEVE informar o arquivo, o campo (quando houver)
  e o motivo.

**Depuração**

- **RN-002-27**: DEVE existir um comando de depuração que cause dano à nave pelas mesmas regras de qualquer
  outro dano e informe o casco resultante.
- **RN-002-28**: O comando de depuração NÃO DEVE funcionar na versão do jogo distribuída aos jogadores.

**Visual provisório**

- **RN-002-29**: Os tiros do jogador DEVEM ser semitransparentes.
- **RN-002-30**: Nave, ponto da hitbox, tiros e fundo NÃO DEVEM usar a família de cores reservada aos
  projéteis inimigos (magenta e laranja brilhantes).
- **RN-002-31**: Um fundo provisório DEVE correr continuamente para a esquerda, sem emendas visíveis e sem
  alterar o movimento da nave ou dos projéteis.

## Critérios de Aceitação *(obrigatório)*

Os números abaixo são dados de teste, não valores de balanceamento.

**RN-002-01** (US1) — A nave responde às 8 direções

```
Dado uma nave parada no centro da área de jogo
Quando cada uma das 8 direções é comandada, primeiro por teclado e depois por controle
Então a nave se move na direção comandada
E para assim que o comando termina
```

**RN-002-02** (US1) — A velocidade é a mesma em qualquer direção e taxa de quadros

```
Dado uma nave com velocidade 400
Quando ela se move por 1 segundo para a direita e, em outro teste, na diagonal
Então percorre 400 unidades nos dois casos
E o resultado é o mesmo a 30, 60 e 120 quadros por segundo
```

**RN-002-03** (US1) — Comandos opostos e simultâneos

```
Dado uma nave com velocidade 400
Quando esquerda e direita são comandadas juntas
Então a nave não se move na horizontal
E, com direita comandada ao mesmo tempo no teclado e no controle, a velocidade continua 400
```

**RN-002-04** (US1) — A nave não sai da área de jogo

```
Dado uma nave próxima de uma borda
Quando ela se move contra a borda por mais tempo que o necessário para alcançá-la
Então ela para com o desenho inteiro dentro da área, encostado na borda
E o mesmo vale para as quatro bordas e os quatro cantos
```

**RN-002-04** (US1) — A nave desliza pela borda

```
Dado uma nave encostada na borda superior
Quando o comando é diagonal, para cima e para a direita
Então ela continua se movendo para a direita, encostada na borda
```

**RN-002-05** (US1) — A área de jogo não muda com a tela

```
Dado telas de proporção 16:9, 16:10 e 21:9
Quando o jogo é exibido em cada uma
Então a área de jogo tem as mesmas dimensões lógicas e aparece inteira nas três
```

**RN-002-25** (US1) — Os dados novos passam na validação

```
Dado o repositório como entregue por esta spec
Quando a validação da spec 001 roda
Então a nave, a arma e o tipo de projétil são conferidos contra seus schemas
E ela termina em sucesso
```

**RN-002-25** (US1) — Referências e valores inválidos são recusados

```
Dado uma nave cuja arma inicial não existe
E uma arma cujo tipo de projétil não existe
E uma arma sem nenhum nível
E uma nave com casco máximo zero
Quando a validação da spec 001 roda
Então ela termina em falha e relata os quatro problemas
```

**RN-002-26** (US1) — O jogo recusa dado inválido ao carregar

```
Dado um dado de nave que viola seu schema
Quando o jogo é iniciado
Então a partida não começa
E o jogo informa o arquivo, o campo e o motivo
E o mesmo ocorre com JSON malformado, campo desconhecido e referência inexistente
```

**RN-002-26** (US1) — O jogo inicia com dados válidos

```
Dado os dados do repositório como entregues por esta spec
Quando o jogo é iniciado
Então a partida começa com a nave e a arma descritas nesses dados
```

**RN-002-30** (US1) — As cores reservadas não são usadas

```
Dado as cores da nave, do ponto da hitbox, dos tiros e do fundo
Quando são comparadas com a família reservada aos projéteis inimigos
Então nenhuma pertence a ela
```

**RN-002-31** (US1) — O fundo corre para a esquerda

```
Dado uma nave parada
Quando o jogo roda por tempo suficiente para o fundo se repetir
Então o fundo se desloca sempre para a esquerda e cobre toda a área de jogo
E a posição da nave não muda
```

**RN-002-15** (US2) — A arma dispara sozinha

```
Dado uma partida que acaba de começar
Quando nenhum comando é dado
Então o primeiro disparo ocorre imediatamente
E o projétil sai da frente da nave, para a direita
E a arma que dispara é a indicada no dado da nave
```

**RN-002-16** (US2) — A cadência segue o dado

```
Dado uma arma com intervalo de 0,25 segundo entre disparos
Quando passam 10,1 segundos desde o primeiro disparo
Então ocorreram 41 disparos, incluindo o primeiro
E o total é o mesmo a 30, 60 e 120 quadros por segundo
```

**RN-002-16** (US2) — Intervalo menor que um quadro

```
Dado uma arma com intervalo de 0,01 segundo entre disparos
Quando passa 1,005 segundo a 60 quadros por segundo desde o primeiro disparo
Então ocorreram 101 disparos, incluindo o primeiro
```

**RN-002-17** (US2) — O disparo usa os valores do nível 1

```
Dado uma arma com nível 1 de dano 8 e 1 projétil, e nível 2 de dano 10 e 2 projéteis
Quando ela dispara
Então sai 1 projétil, que leva dano 8
```

**RN-002-18** (US2) — Vários projéteis em um disparo

```
Dado uma arma com 3 projéteis por disparo e espaçamento 20
Quando ela dispara com a nave na altura 500
Então 3 projéteis saem ao mesmo tempo, nas alturas 480, 500 e 520
E seguem paralelos para a direita
```

**RN-002-19** (US2) — O projétil segue em linha reta

```
Dado um tipo de projétil com velocidade 900
Quando um projétil é disparado enquanto a nave se move para cima
Então, após 1 segundo, ele avançou 900 unidades para a direita, na mesma altura
E o resultado é o mesmo a 30, 60 e 120 quadros por segundo
```

**RN-002-29** (US2) — Os tiros deixam ver o que há atrás

```
Dado um tiro do jogador sobre o fundo
Quando ele é exibido
Então ele é visível e semitransparente
```

**RN-002-06** (US3) — O casco começa cheio

```
Dado uma nave com casco máximo 100
Quando a partida começa
Então o casco é 100
```

**RN-002-07** (US3) — O dano reduz o casco até zero

```
Dado uma nave com casco 100
Quando ela sofre 30 de dano
Então o casco passa a 70
E, com casco 20, um dano de 30 leva o casco a 0
```

**RN-002-08** (US3) — Dano não positivo é ignorado

```
Dado uma nave com casco máximo 100 e casco 100
Quando ela recebe um dano de 0 e outro de -10
Então o casco continua 100
E a nave não fica invulnerável
```

**RN-002-09** (US3) — Dano é ignorado durante a invulnerabilidade

```
Dado uma nave com casco 100 e invulnerabilidade de 1 segundo
Quando ela sofre 10 de dano e, meio segundo depois, outros 10
Então o casco é 90
E a invulnerabilidade termina 1 segundo após o primeiro dano
```

**RN-002-09** (US3) — A nave volta a sofrer dano

```
Dado uma nave com invulnerabilidade de 1 segundo, que sofreu 10 de dano e está com casco 90
Quando ela recebe 10 de dano exatamente 1 segundo depois do anterior
Então o casco passa a 80
E uma nova invulnerabilidade começa
```

**RN-002-09** (US3) — Dois danos no mesmo instante

```
Dado uma nave vulnerável com casco 100
Quando ela recebe 10 e depois 15 de dano no mesmo instante
Então só o primeiro conta e o casco é 90
```

**RN-002-10** (US3) — A nave pisca enquanto está invulnerável

```
Dado uma nave que acaba de sofrer dano
Quando a invulnerabilidade está em curso
Então a nave alterna entre mais e menos visível ao menos duas vezes
E, terminada a invulnerabilidade, fica normalmente visível e não pisca mais
```

**RN-002-11** (US3) — A hitbox é menor que o desenho

```
Dado a nave do repositório
Quando sua hitbox é comparada com seu desenho
Então a hitbox é menor na largura e na altura
E está centrada na nave, também enquanto ela se move
```

**RN-002-12** (US3) — O ponto mostra a hitbox

```
Dado uma nave em jogo
Quando ela se move ou pisca
Então o ponto brilhante continua visível, sobre a nave
E coincide em posição e tamanho com a hitbox
```

**RN-002-13** (US3) — A destruição é anunciada uma vez

```
Dado uma nave com casco 10
Quando ela sofre 10 de dano e, em seguida, mais 10
Então a destruição é anunciada exatamente uma vez
E um dano que deixa o casco acima de zero não a anuncia
```

**RN-002-14** (US3) — A nave destruída sai de ação

```
Dado uma nave destruída, com projéteis seus ainda na tela
Quando comandos de movimento são dados e o tempo passa
Então a nave não aparece, não se move e não dispara
E os projéteis na tela seguem até sair dela
```

**RN-002-27** (US3) — O comando de depuração causa dano

```
Dado uma versão de desenvolvimento do jogo em execução
Quando o comando de depuração é acionado duas vezes durante a mesma invulnerabilidade
Então só o primeiro acionamento reduz o casco
E o casco resultante é informado a cada acionamento
```

**RN-002-28** (US3) — O comando não existe na versão distribuída

```
Dado o jogo configurado como na versão distribuída aos jogadores
Quando o comando de depuração é acionado
Então o casco não muda
```

**RN-002-20** (US4) — Os projéteis são reaproveitados

```
Dado uma arma que já disparou e cujos primeiros projéteis voltaram ao pool
Quando ela continua disparando por mais 60 segundos no mesmo ritmo
Então nenhum projétil é criado nem destruído nesse período
```

**RN-002-21** (US4) — O projétil volta ao pool ao sair da tela

```
Dado um projétil que cruza a borda direita
Quando parte dele ainda está na área de jogo
Então ele continua ativo
E volta ao pool quando está inteiramente fora
E o mesmo vale para as outras três bordas
```

**RN-002-22** (US4) — O reaproveitado se comporta como novo

```
Dado um projétil que voltou ao pool após um disparo com dano 8 e velocidade 900
Quando ele é reaproveitado em um disparo com dano 5, velocidade 300 e outro tipo
Então ele parte da posição do novo disparo, com dano 5, velocidade 300 e o novo tipo
```

**RN-002-23** (US4) — O pool cresce quando falta projétil

```
Dado um pool com 10 projéteis, todos ativos
Quando mais 1 projétil é pedido
Então ele é disparado e os 10 anteriores seguem ativos
E, depois que todos voltam, 11 disparos seguidos não criam nenhum projétil
```

**RN-002-24** (US4) — 1.000 projéteis ativos com folga no PC

```
Dado o teste de carga em execução no PC de desenvolvimento
E 1.000 projéteis ativos, repostos ao sair da tela
Quando ele roda por 60 segundos
Então ao menos 99% dos quadros ficam prontos em até 1/120 de segundo, sem contar a espera pela tela
E nenhum projétil é criado durante a medição
E o teste termina em falha se uma das condições não for cumprida
```

**RN-002-24** (US4) — 1.000 projéteis ativos no Steam Deck (pendente até o portão da etapa 2)

```
Dado o mesmo teste de carga em execução no Steam Deck
Quando ele roda por 60 segundos
Então ao menos 99% dos quadros ficam prontos em até 1/60 de segundo, sem contar a espera pela tela
E nenhum projétil é criado durante a medição
```

### Casos de Limite

- O que acontece quando o direcional analógico está levemente inclinado? Dentro de uma pequena zona neutra,
  conta como sem comando (RN-002-01); fora dela, vale a mais próxima das 8 direções, com velocidade total
  (RN-002-02).
- O que acontece quando o controle é desconectado em movimento? Deixa de haver comando e a nave para; o
  teclado continua funcionando (RN-002-01).
- O que acontece quando o dano é maior que o casco restante? O casco fica em zero e a nave é destruída
  (RN-002-07, RN-002-13).
- O que acontece quando um dano destrói a nave? Não há invulnerabilidade nem piscar (RN-002-09, RN-002-14).
- O que acontece quando a nave está encostada na borda direita? Ela continua disparando; o projétil volta ao
  pool assim que estiver inteiramente fora (RN-002-15, RN-002-21).
- O que acontece com um projétil que nasce em parte fora da tela, por causa do espaçamento? Fica ativo
  enquanto alguma parte estiver dentro; se nascer inteiramente fora, volta logo ao pool (RN-002-21).
- O que acontece quando o número de projéteis por disparo é par? Nenhum sai do centro: metade fica acima e
  metade abaixo, à mesma distância entre vizinhos (RN-002-18).
- O que acontece depois que a nave é destruída? O fundo continua correndo e nada mais ocorre; para jogar de
  novo, reabre-se o jogo, até as specs que tratam do fim de run (RN-002-14).

## Dados Afetados *(obrigatório)*

| Schema | Mudança | Conteúdo |
| --- | --- | --- |
| `data/schemas/ship.json` | Criado | Nave: identificador, nome, `velocidade`, `casco_max`, `invulnerabilidade_s`, `tamanho` do desenho (largura e altura), `hitbox_raio` e `arma_inicial` (referência a uma arma) |
| `data/schemas/weapon.json` | Criado | Arma: identificador, `projetil` (referência a um tipo de projétil), `espacamento` e `niveis`, lista com ao menos um nível, cada um com `dano`, `cadencia_s` e `projeteis` |
| `data/schemas/projectile.json` | Criado | Tipo de projétil: identificador, `velocidade` e `raio` |

Todos os valores numéricos são maiores que zero, exceto `espacamento`, que pode ser zero; `projeteis` é
inteiro.

Dados criados: a nave inicial, em `data/ships/`; a arma inicial, em `data/weapons/`; e seu tipo de projétil,
em `data/projectiles/`. As pastas `data/ships` e `data/projectiles` são novas. Os valores de partida são os
do GDD, quando ele os define.

## Fora de Escopo *(obrigatório)*

- Inimigos, seus projéteis e qualquer colisão (spec 003). A hitbox é definida e exibida, mas nada a atinge
  ainda.
- XP e níveis (spec 004); sorteio de upgrades (spec 005).
- Subida de nível, evolução e armas adicionais (spec 008): os campos `nivel_max` e `evolucao` do GDD entram no
  schema com ela.
- Fases e a velocidade de rolagem definida por elas (spec 006).
- HUD, menus, pausa e barra de casco (spec 009); remapeamento de comandos (spec 025).
- Habilidade especial, Reator de Emergência, cura e fim de run.
- Outras naves jogáveis (spec 022).
- Áudio e arte final.
- Desempenho com 300 inimigos ao mesmo tempo: entra quando eles existirem.

## Critérios de Sucesso *(obrigatório)*

- **CS-002-01**: Quem abre o jogo pela primeira vez move a nave e a vê atirar em até 10 segundos, sem
  instruções.
- **CS-002-02**: Uma sessão de 10 minutos, com teclado e com controle, termina sem erros e sem que a nave
  saia da tela.
- **CS-002-03**: Com 1.000 projéteis na tela por 60 segundos, o jogo mantém 60 quadros por segundo com
  folga de 2 vezes no PC de desenvolvimento. No Steam Deck, mantém 60 quadros por segundo; isso pode ser
  comprovado depois da conclusão da spec, até o portão da etapa 2.
- **CS-002-04**: Mudar velocidade, casco, invulnerabilidade, dano, cadência ou número de projéteis exige
  editar só arquivos de dados.
- **CS-002-05**: 100% das amostras inválidas de nave, arma e projétil são recusadas tanto pela verificação
  automática quanto pelo jogo ao carregar.

## Premissas

- **8 direções também no analógico**: seguindo o pedido, o direcional analógico não oferece ângulos livres nem
  velocidade proporcional à inclinação.
- **Movimento sem inércia**: a nave responde e para na hora, como nos shmups clássicos.
- **Comandos**: setas e WASD no teclado; analógico esquerdo e direcional digital no controle.
- **Validação no carregamento**: não estava no pedido. A spec 001 a adiou para a primeira spec em que o jogo
  carrega dados, que é esta, e o princípio III da constituição a exige.
- **Fundo provisório**: o pedido fala em tela de rolagem lateral, mas o dado de fase só chega na spec 006. Até
  lá, a velocidade do fundo é um detalhe visual, sem efeito no jogo.
- **Início direto**: sem menus, o jogo abre já na partida.
- **Dano de depuração**: a quantidade não é valor de balanceamento e pode ficar fora de `data/`.
- **Teste de carga**: não há um Steam Deck disponível nem previsão de ter um. O ambiente de referência é o PC
  de desenvolvimento (Ryzen 5 3400G e RTX 3050), cujo processador é de classe parecida com a do aparelho. A
  folga de 2 vezes é uma margem de engenharia, não uma equivalência medida: a placa de vídeo do PC é bem mais
  forte, e o Steam Deck tem energia limitada. A mesma carga deve poder rodar no aparelho, sem mudanças. A
  integração contínua só detecta regressões, pois seu hardware não é o de referência.
- **Pool compartilhável**: o pool atende tipos diferentes de projétil para que os inimigos possam usá-lo na
  spec 003.
- Depende da spec 001, concluída: esqueleto, validação de dados e verificação automática.

## Mudanças durante a Implementação

- **RN-002-16**: no teste da história 2, os tiros pareceram espaçados demais. A cadência do nível 1 da arma
  inicial passou de 0,6 para 0,4 s, no dado e no exemplo do GDD; a regra não mudou.
- **RN-002-21**: "inteiramente fora" vale também nos cantos: conta a distância do projétil à área de jogo, e
  não só a cada borda.
- **RN-002-24**: o teste de carga mantém até 1.050 projéteis, para que nunca haja menos de 1.000 ativos, nem
  no passo em que alguns saem da tela.
- **RN-002-27**: o casco resultante é informado na tela e no log. O comando passou da tecla F9 para K,
  porque F9 suspende o jogo no editor do Godot.

## Questões em Aberto *(obrigatório)*

Nenhuma.
