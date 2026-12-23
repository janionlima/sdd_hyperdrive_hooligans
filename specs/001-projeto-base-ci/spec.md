# Especificação da Feature: Projeto base e integração contínua

**Spec**: `001-projeto-base-ci`

**Criada em**: 2026-12-22

**Status**: Aprovada em 2026-12-22 (RN-001-18 revisada na mesma data, com o plano;
RN-001-20 revisada em 2026-12-23, após a análise; atualizada na mesma data, ao fim da implementação)

**Entrada**: Descrição do usuário: "Spec 001 — Projeto base e integração contínua (Etapa 0 do roadmap em docs/gdd.md, seções 'Arquitetura técnica' e 'Qualidade'). Objetivo: ter o esqueleto do jogo e um pipeline que impeça código ou dado inválido de entrar no repositório, antes de qualquer mecânica."

## Contexto *(obrigatório)*

O projeto tem GDD e constituição, mas ainda não tem jogo nem verificação automática. Sem uma base
comum, cada mecânica futura teria de inventar sua estrutura, e erros de dado ou de regra só
apareceriam durante uma run.

Esta feature entrega o esqueleto do jogo e um pipeline que recusa código ou dado inválido. Quem se
beneficia diretamente é a pessoa que desenvolve o jogo; o jogador ganha indiretamente, porque um dado
inválido quebra o build e nunca a run dele.

Referências: `docs/gdd.md`, seções "Arquitetura técnica", "Modelo de dados", "Roadmap de specs"
(Etapa 0) e "Qualidade, riscos e questões em aberto"; constituição, princípios II a VI.

**Portão da etapa**: a integração contínua roda testes de dados e de domínio.

## Clarifications

### Session 2026-12-22

- Q: Quando um arquivo de dados tem um campo que o schema não conhece, a validação deve falhar? → A: Sim, sempre; todo campo precisa estar declarado no schema.
- Q: A mesma seed deve gerar a mesma sequência também em sistemas operacionais diferentes e depois de atualizações do jogo ou da engine? → A: Em todos os sistemas suportados; uma atualização pode mudar a sequência, mas só de forma explícita, porque um teste com valores de referência acusa a mudança.
- Q: Em quais sistemas operacionais a integração contínua deve rodar as verificações? → A: Só Linux; o Windows fica coberto pela verificação local.
- Q: O nome de cada arquivo de dados deve ser igual ao identificador do item que ele contém? → A: Sim; um item por arquivo, com nome igual ao identificador, e a validação falha se forem diferentes.
- Q: Quando há alterações ainda sem commit na pasta do projeto, o que a verificação local antes do push deve conferir? → A: O conteúdo do commit que está sendo enviado, ignorando alterações sem commit.

## Histórias *(obrigatório)*

### História 1 (US1) - Esqueleto do jogo que abre e roda (Prioridade: P1)

Como pessoa desenvolvedora, quero um projeto vazio, já organizado nas camadas do GDD, para começar
cada mecânica no lugar certo e sobre algo que funciona.

**Por que esta prioridade**: todas as outras histórias e specs dependem de o projeto existir.

**Teste independente**: clonar o repositório, rodar o projeto e ver a cena inicial sem erros.

**Regras cobertas**: RN-001-01, RN-001-02

---

### História 2 (US2) - Dados inválidos são recusados (Prioridade: P1)

Como pessoa desenvolvedora, quero que todo dado do jogo seja conferido contra seu schema para
descobrir erros antes que cheguem a uma run.

**Por que esta prioridade**: o conteúdo do jogo é todo orientado a dados; é metade do portão da etapa.

**Teste independente**: rodar a validação com o exemplo válido (passa) e com amostras inválidas
(falha, apontando o problema).

**Regras cobertas**: RN-001-03 a RN-001-10, RN-001-22, RN-001-25

---

### História 3 (US3) - Regras de domínio testadas sem abrir o editor (Prioridade: P1)

Como pessoa desenvolvedora, quero rodar os testes de domínio por um único comando, sem interface
gráfica, para verificar regras em segundos.

**Por que esta prioridade**: a constituição exige teste para todo critério; é a outra metade do portão.

**Teste independente**: rodar o comando e ver o teste do gerador aleatório passar; quebrar a regra de
propósito e ver o comando falhar.

**Regras cobertas**: RN-001-11 a RN-001-15, RN-001-23

---

### História 4 (US4) - Integração contínua protege o repositório (Prioridade: P2)

Como pessoa desenvolvedora, quero que as verificações rodem sozinhas a cada envio para que nada
inválido entre por esquecimento.

**Por que esta prioridade**: automatiza as histórias 2 e 3, das quais depende.

**Teste independente**: abrir um pull request com um dado inválido e ver a verificação falhar e o
merge ficar bloqueado; corrigir o dado e ver o merge ser liberado.

**Regras cobertas**: RN-001-16 a RN-001-21, RN-001-24

## Regras de Negócio *(obrigatório)*

**Esqueleto**

- **RN-001-01**: O projeto DEVE abrir e rodar uma cena inicial sem erros.
- **RN-001-02**: Um clone novo do repositório DEVE conter todas as pastas da estrutura, mesmo as ainda
  sem conteúdo: `src/domain`, `src/systems`, `src/behaviors`, `src/presentation`, `src/platform`,
  `data/schemas`, `data/enemies`, `data/weapons`, `data/upgrades`, `data/stages`,
  `data/collectibles`, `data/achievements`, `tests/domain`, `tests/systems` e `tests/simulation`.

**Validação de dados**

- **RN-001-03**: Todo arquivo JSON em `data/`, exceto os de `data/schemas/`, DEVE ser conferido contra
  o schema do seu tipo; o tipo é dado pela pasta em que o arquivo está.
- **RN-001-04**: Um dado que viola seu schema DEVE fazer a validação falhar.
- **RN-001-05**: Uma referência a um item inexistente DEVE fazer a validação falhar. O schema de cada
  tipo declara quais campos são referências e a que tipo apontam.
- **RN-001-06**: Um arquivo JSON que não pode ser lido, ou cujo tipo não tem schema, DEVE fazer a
  validação falhar; nenhum arquivo é ignorado em silêncio.
- **RN-001-07**: Um schema malformado DEVE fazer a validação falhar.
- **RN-001-08**: Dois itens do mesmo tipo com o mesmo identificador DEVEM fazer a validação falhar.
- **RN-001-09**: A validação DEVE relatar todos os problemas encontrados em uma única execução, cada um
  com o arquivo, o campo (quando houver) e o motivo.
- **RN-001-10**: O repositório DEVE conter ao menos um schema e um dado válido desse tipo, que passam na
  validação.
- **RN-001-22**: Um campo não declarado no schema, em qualquer nível do dado, DEVE fazer a validação
  falhar.
- **RN-001-25**: Cada arquivo de dados DEVE conter um único item, e seu nome, sem a extensão, DEVE ser
  igual ao identificador do item; caso contrário, a validação falha.

**Testes de domínio**

- **RN-001-11**: Os testes de domínio DEVEM rodar por um único comando, sem abrir o editor nem exigir
  tela.
- **RN-001-12**: O comando de testes DEVE terminar em falha quando qualquer teste falha e em sucesso
  quando todos passam.
- **RN-001-13**: Uma execução que não encontra nenhum teste, ou que não consegue carregar um arquivo de
  teste, DEVE terminar em falha.
- **RN-001-14**: O gerador aleatório de domínio DEVE produzir a mesma sequência sempre que for iniciado
  com a mesma seed.
- **RN-001-15**: A sequência do gerador NÃO DEVE ser afetada por sorteios feitos fora dele.
- **RN-001-23**: A sequência de uma seed DEVE ser a mesma em todos os sistemas suportados e igual aos
  valores de referência gravados no repositório. Mudar a sequência exige alterar esses valores de forma
  explícita.

**Integração contínua**

- **RN-001-16**: A validação de dados e os testes automatizados DEVEM rodar a cada push, em qualquer
  branch, e a cada pull request.
- **RN-001-24**: A integração contínua DEVE rodar em Linux, e a verificação local DEVE funcionar no
  Windows.
- **RN-001-17**: Se a validação ou qualquer teste falhar, a verificação DEVE ser marcada como falha e
  indicar qual das etapas falhou.
- **RN-001-18**: A `main` do repositório remoto NÃO DEVE receber um commit cuja verificação falhou ou não
  terminou, seja por pull request, seja por push direto. Não há isenção, nem para administradores.
- **RN-001-19**: As verificações da integração contínua DEVEM ser executáveis localmente pelos mesmos
  comandos.
- **RN-001-20**: Em um clone com a verificação local ativada, todo push DEVE antes rodar a validação de
  dados e os testes automatizados sobre o conteúdo do commit enviado, e DEVE ser impedido se algum
  falhar. Alterações sem commit não influenciam o resultado nem são modificadas. Um push de tag verifica o
  commit apontado; um push que só apaga branches ou tags não envia conteúdo e segue sem verificação.
- **RN-001-21**: A verificação local DEVE ser ativada por um único comando documentado, uma vez por clone.

## Critérios de Aceitação *(obrigatório)*

**RN-001-01** (US1) — O projeto roda a cena inicial

```
Dado um clone novo do repositório
Quando o projeto é executado
Então a cena inicial é carregada
E nenhum erro é registrado
```

**RN-001-02** (US1) — A estrutura de pastas está completa

```
Dado um clone novo do repositório
Quando a estrutura é comparada com a lista da RN-001-02
Então todas as pastas existem
```

**RN-001-03** (US2) — Todo dado é conferido contra o schema do seu tipo

```
Dado que existem dados válidos de dois tipos diferentes, um deles em subpasta
Quando a validação roda
Então cada arquivo é conferido contra o schema do próprio tipo
E o total de arquivos conferidos é igual ao total de dados existentes
```

**RN-001-04** (US2) — Dado que viola o schema é recusado

```
Dado um item sem um campo obrigatório do schema
Quando a validação roda
Então ela termina em falha
E o relato cita o arquivo e o campo ausente
```

**RN-001-05** (US2) — Referência inexistente é recusada

```
Dado um item cujo campo de referência aponta para "chefe_inexistente"
E que nenhum item do tipo referenciado tem esse identificador
Quando a validação roda
Então ela termina em falha
E o relato cita o arquivo, o campo e "chefe_inexistente"
```

**RN-001-05** (US2) — Referência existente é aceita

```
Dado um item cujo campo de referência aponta para um item existente do tipo declarado
Quando a validação roda
Então ela termina em sucesso
```

**RN-001-06** (US2) — Arquivo ilegível ou sem schema é recusado

```
Dado um arquivo com JSON malformado
E outro arquivo, bem formado, de um tipo sem schema
Quando a validação roda
Então ela termina em falha
E o relato cita os dois arquivos com motivos distintos
```

**RN-001-07** (US2) — Schema malformado é recusado

```
Dado um schema malformado
Quando a validação roda
Então ela termina em falha
E o relato cita o arquivo do schema
```

**RN-001-08** (US2) — Identificador repetido é recusado

```
Dado dois itens do mesmo tipo com o identificador "item_a", em subpastas diferentes
Quando a validação roda
Então ela termina em falha
E o relato cita os dois arquivos e "item_a"
```

**RN-001-09** (US2) — Todos os problemas aparecem de uma vez

```
Dado três arquivos inválidos, cada um com um problema diferente
Quando a validação roda uma única vez
Então o relato contém os três problemas
E cada um traz o arquivo e o motivo
```

**RN-001-10** (US2) — O exemplo do repositório é válido

```
Dado o repositório como entregue por esta spec
Quando a validação roda
Então ao menos um dado é conferido contra seu schema
E ela termina em sucesso
```

**RN-001-22** (US2) — Campo desconhecido é recusado

```
Dado um item válido, exceto por um campo "raridde" que o schema não declara
Quando a validação roda
Então ela termina em falha
E o relato cita o arquivo e "raridde"
E o mesmo ocorre quando o campo desconhecido está dentro de um objeto aninhado
```

**RN-001-25** (US2) — Nome de arquivo diferente do identificador é recusado

```
Dado um arquivo "item_b.json" cujo item tem o identificador "item_a"
Quando a validação roda
Então ela termina em falha
E o relato cita o arquivo e "item_a"
E um arquivo que contém uma lista de itens também é recusado
```

**RN-001-11** (US3) — Os testes rodam sem editor e sem tela

```
Dado um ambiente sem interface gráfica
Quando o comando de testes é executado
Então os testes de domínio rodam até o fim
E o resultado de cada teste é relatado
```

**RN-001-12** (US3) — O resultado do comando reflete os testes

```
Dado um conjunto de testes em que um falha
Quando o comando de testes é executado
Então ele termina em falha e identifica o teste que falhou
E, com todos os testes passando, ele termina em sucesso
```

**RN-001-13** (US3) — Execução sem testes não passa por engano

```
Dado um conjunto sem nenhum teste
Quando o comando de testes é executado
Então ele termina em falha
E o mesmo ocorre quando um arquivo de teste não pode ser carregado
```

**RN-001-14** (US3) — Mesma seed, mesma sequência

```
Dado dois geradores iniciados com a seed 12345
Quando cada um sorteia 100 valores
Então as duas sequências são idênticas
E um gerador iniciado com a seed 54321 produz uma sequência diferente
```

**RN-001-15** (US3) — Sorteios externos não interferem

```
Dado dois geradores iniciados com a seed 12345
Quando, entre os sorteios de um deles, outros geradores são usados
Então as duas sequências continuam idênticas
```

**RN-001-23** (US3) — A sequência não muda sem aviso

```
Dado os valores de referência gravados para a seed 12345
Quando um gerador iniciado com essa seed sorteia a mesma quantidade de valores
Então a sequência é idêntica à de referência em qualquer sistema suportado
E, se uma atualização alterar a sequência, o teste falha até a referência ser alterada
```

**RN-001-16** (US4) — As verificações rodam a cada envio

```
Dado um commit novo em qualquer branch
Quando ele é enviado ao repositório ou incluído em um pull request
Então a validação de dados e os testes automatizados rodam para esse commit
```

**RN-001-17** (US4) — A falha é visível e identificada

```
Dado um commit com um dado inválido e todos os testes passando
Quando a integração contínua roda
Então a verificação é marcada como falha
E a validação de dados aparece como a etapa que falhou
```

**RN-001-18** (US4) — Falha bloqueia o merge

```
Dado um pull request para a main cuja verificação falhou
Quando se tenta mesclá-lo, inclusive como administrador
Então o merge é impedido
E passa a ser permitido quando um novo commit faz a verificação passar
```

**RN-001-18** (US4) — Push direto na main exige verificação aprovada

```
Dado um commit cuja verificação falhou, ou ainda não terminou, no repositório remoto
Quando se tenta enviá-lo direto para a main, inclusive como administrador
Então o push é recusado
E o push de um commit já verificado com sucesso é aceito
```

**RN-001-19** (US4) — O mesmo resultado localmente

```
Dado um commit cuja verificação falhou na integração contínua por um dado inválido
Quando os mesmos comandos rodam localmente sobre esse commit
Então eles falham pelo mesmo motivo
```

**RN-001-20** (US4) — Push com falha é impedido antes do envio

```
Dado um clone com a verificação local ativada
E um commit na main com um dado inválido
Quando se tenta fazer o push
Então a validação e os testes rodam antes do envio
E o push é impedido, com o motivo da falha
E o repositório remoto não recebe o commit
```

**RN-001-20** (US4) — Push válido segue normalmente

```
Dado um clone com a verificação local ativada
E um commit em que todas as verificações passam
Quando se faz o push para um branch de verificação
Então o commit chega ao repositório remoto
```

**RN-001-20** (US4) — Alterações sem commit não influenciam o resultado

```
Dado um clone com a verificação local ativada
E um commit com um dado inválido, corrigido na pasta mas ainda sem commit
Quando se tenta fazer o push
Então o push é impedido
E a correção sem commit continua intacta na pasta
```

**RN-001-20** (US4) — Tags são verificadas e exclusões seguem

```
Dado um clone com a verificação local ativada
Quando se tenta enviar uma tag que aponta para um commit com um dado inválido
Então o push é impedido
E um push que só apaga um branch ou uma tag segue sem verificação
```

**RN-001-21** (US4) — A ativação é feita uma vez por clone

```
Dado um clone novo, com os pré-requisitos instalados
Quando o comando de ativação documentado é executado uma vez
Então todos os pushes seguintes desse clone passam pela verificação local
```

**RN-001-24** (US4) — Linux e Windows ficam cobertos

```
Dado um mesmo commit válido
Quando as verificações rodam na integração contínua, em Linux, e localmente, no Windows
Então as duas execuções terminam em sucesso
```

### Casos de Limite

- O que acontece quando uma pasta de tipo está vazia? É válido: nem toda pasta tem conteúdo ainda
  (RN-001-02, RN-001-03).
- O que acontece quando não há nenhum dado em `data/`? Não ocorre no repositório, que sempre mantém ao
  menos um exemplo (RN-001-10).
- O que acontece com um arquivo JSON solto em `data/`, fora das pastas de tipo? Não tem tipo nem schema,
  portanto a validação falha (RN-001-06).
- O que acontece quando o nome do arquivo e o identificador diferem só em maiúsculas e minúsculas? São
  considerados diferentes, em qualquer sistema, e a validação falha (RN-001-25).
- O que acontece quando validação e testes falham juntos? As duas falhas são informadas (RN-001-17).
- O que acontece quando a verificação local é pulada de propósito ou não foi ativada? Em outros
  branches, o push é aceito e a integração contínua marca a falha (RN-001-16, RN-001-17). Na `main`, o
  repositório remoto recusa o commit que não tem verificação aprovada (RN-001-18).
- O que acontece com um erro que só aparece no Windows, enviado sem a verificação local? A integração
  contínua não o detecta; ele aparece na próxima verificação local no Windows (RN-001-24).
- O que acontece quando a verificação local não consegue rodar, por falta de um pré-requisito? O push é
  impedido e o motivo é informado (RN-001-20).
- Onde ficam as amostras inválidas usadas nos testes da validação? Fora de `data/`, para não reprovar o
  próprio repositório (RN-001-03).

## Dados Afetados *(obrigatório)*

| Schema | Mudança | Conteúdo |
| --- | --- | --- |
| `data/schemas/collectible.json` | Criado | Identificador, raridade e valor do colecionável, conforme o "Modelo de dados" do GDD |

O dado de exemplo é a Hyperdrive Cell, em `data/collectibles/hyperdrive_cell.json`. Os demais tipos ganham schema nas specs
que os introduzem.

## Fora de Escopo *(obrigatório)*

- Mecânicas de jogo, arte, áudio e integração com a Steam.
- Schemas dos demais tipos: cada um nasce com a spec do seu sistema (a partir da 003).
- Validação no carregamento do jogo, exigida pelo princípio III: entra com a primeira spec em que o jogo
  carrega dados. Aqui, a validação cobre só a integração contínua e a execução local.
- Testes de simulação com bots e teste de carga: só a pasta é criada; dependem de mecânicas.
- Geração e publicação de executáveis.
- Glossário (`specs/glossary.md`).

## Critérios de Sucesso *(obrigatório)*

- **CS-001-01**: Quem clona o repositório, com os pré-requisitos instalados, roda o jogo e todas as
  verificações em menos de 10 minutos, seguindo só a documentação do projeto.
- **CS-001-02**: 100% das amostras inválidas (violação de schema, campo desconhecido, referência
  inexistente, JSON malformado, tipo sem schema, schema malformado, identificador repetido e nome de
  arquivo divergente) são recusadas.
- **CS-001-03**: O resultado da integração contínua aparece em até 5 minutos após o envio.
- **CS-001-04**: Dez execuções seguidas das verificações sobre o mesmo commit dão o mesmo resultado.

## Premissas

- A engine é a definida na constituição (Godot 4). A versão exata e o framework de testes (GUT ou
  gdUnit4) são decisões do plano.
- O exemplo de dado é um colecionável por ser a entidade mais simples do GDD. Como ela não tem
  referências, a RN-001-05 é verificada com amostras de teste.
- Os sistemas suportados são Windows e Linux (incluindo Steam Deck), como no GDD. A verificação em Linux
  representa também o Steam Deck.
- "Testes automatizados", na integração contínua, inclui os de domínio e também o que verifica a cena
  inicial (RN-001-01), pois a constituição exige teste para todo critério.
- A identificação repetida (RN-001-08) não estava no pedido; foi incluída porque tornaria ambígua a
  checagem de referências.
- O bloqueio de merge depende de uma configuração no GitHub, feita por quem administra o repositório.
  Em repositórios privados, ela pode exigir um plano pago.
- Decisão de 2026-12-22: o projeto continua sem exigir pull requests, mas a `main` remota só aceita commits
  já verificados, sem isenções. Como a verificação precisa existir antes, um commit novo é enviado primeiro
  a outro branch e, depois de aprovado, à `main`. A verificação local antecipa as falhas.
- A verificação manual de 10 minutos da definição de pronto se reduz, nesta spec, a deixar a cena
  inicial rodando sem erros.

## Mudanças durante a Implementação

- **RN-001-07 e RN-001-22**: um schema também é malformado quando deixa um campo sem tipo ou uma lista sem a
  descrição dos seus itens. Sem isso, um campo desconhecido poderia passar dentro deles.
- **RN-001-10 e RN-001-17**: a validade dos dados do repositório é conferida só pela etapa de dados, para que um
  dado inválido apareça apenas nela.
- **RN-001-13**: uma execução em que todos os testes são pulados conta como execução sem testes e falha.

## Questões em Aberto *(obrigatório)*

Nenhuma.
