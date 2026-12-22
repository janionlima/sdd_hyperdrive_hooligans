# Constituição do Hyperdrive Hooligans

Os termos DEVE, NÃO DEVE e PODE indicam, respectivamente, obrigação, proibição e permissão.

## Princípios Fundamentais

### I. Spec Antes de Código

- Toda mudança no jogo DEVE nascer de uma spec aprovada por uma pessoa.
- Nenhuma regra PODE ser implementada sem constar na spec.
- Quando spec e jogo divergem, um dos dois DEVE ser corrigido de forma explícita, nunca em silêncio.
- Exceção: spikes descartáveis, feitos para testar diversão, PODEM existir fora do fluxo. Seu código
  NÃO DEVE ser incorporado ao jogo.

**Justificativa**: a spec é a fonte da verdade; sem isso, perde-se a rastreabilidade entre a decisão
de design e o comportamento do jogo.

### II. Camadas com Dependência Só para Baixo

- As dependências DEVEM seguir Apresentação → Sistemas → Domínio → Dados. Nenhuma camada PODE
  depender de outra acima dela.
- A Plataforma (save, entrada, Steam) usa o Domínio; o Domínio NÃO DEVE conhecer a Plataforma.
- A Apresentação só escuta sinais e NÃO DEVE alterar o estado do jogo.

**Justificativa**: trocar a arte ou a engine não pode exigir mudanças nas regras.

### III. Conteúdo Orientado a Dados

- Inimigos, armas, upgrades, fases, colecionáveis e conquistas DEVEM ser arquivos JSON validados por
  schema, no carregamento e na integração contínua.
- Dado inválido ou referência inexistente DEVE quebrar o build, nunca a run do jogador.
- Valores de balanceamento DEVEM ficar só nos dados, nunca no código nem no texto da spec.
- Conteúdo novo que use comportamentos existentes NÃO DEVE exigir código novo.

**Justificativa**: ajustar e ampliar o jogo precisa ser barato e seguro.

### IV. Domínio Sem Engine

- As classes de domínio NÃO DEVEM herdar de `Node` nem depender de cenas.
- Todas as regras de domínio DEVEM rodar em testes headless.

**Justificativa**: regras puras são rápidas de testar e concentram a parte mais precisa das specs.

### V. Teste por Critério

- Todo critério de aceitação DEVE ter ao menos um teste automatizado, escrito antes da implementação.
- O teste DEVE citar o ID da regra que verifica (ex.: `RN-004-02`).

**Justificativa**: o ID liga spec, teste e commit, e torna verificável que a spec foi cumprida.

### VI. Determinismo

- Todo sorteio DEVE usar o gerador aleatório semeado da run. Geradores globais ou sem seed são
  proibidos nas regras do jogo.
- A mesma seed, com as mesmas entradas, DEVE reproduzir a mesma run.

**Justificativa**: depurar bugs e simular balanceamento depende de runs reproduzíveis.

### VII. Desempenho

- O jogo DEVE manter 60 fps no Steam Deck com 300 inimigos e 1.000 projéteis na tela.
- Projéteis, inimigos e itens DEVEM usar pool de objetos; criá-los e destruí-los a cada quadro é
  proibido.
- A meta DEVE ser verificada por teste de carga automático.

**Justificativa**: a densidade de tela é parte do gênero, e o pool é caro de introduzir depois.

### VIII. Legibilidade

- Projéteis inimigos DEVEM usar a família de cores reservada: magenta e laranja brilhantes com borda
  branca.
- Essa família NÃO DEVE aparecer no cenário nem nos tiros do jogador.
- Em conflito com qualquer escolha estética, a legibilidade prevalece.

**Justificativa**: o pilar "caos legível" exige que o jogador sempre distinga o que o fere.

## Restrições Técnicas

- **Engine e linguagem**: Godot 4 com GDScript.
- **Testes**: GUT ou gdUnit4, em modo headless.
- **Plataformas**: PC (Windows, Linux e Steam Deck), com controle e teclado; apenas single-player.
- **Resolução lógica**: 1920×1080, escalada para outras telas.
- **Save**: o formato DEVE ser versionado, com migração especificada a cada mudança.

A integração contínua DEVE cobrir os níveis de teste aplicáveis à mudança:

| Nível | O que verifica |
| --- | --- |
| Dados | Todo JSON passa no schema e as referências existem |
| Domínio | Regras puras, sem engine, com ao menos um teste por critério de aceitação |
| Sistemas | Cenas pequenas em modo headless |
| Simulação | Runs com bot e seed fixa, dentro das faixas de balanceamento da spec |

## Fluxo de Desenvolvimento e Definição de Pronto

O ciclo é: especificar, aprovar, planejar, quebrar em tarefas e implementar com testes primeiro.

- A aprovação de cada etapa DEVE ser humana, mesmo quando um agente gera o artefato.
- Questões em aberto bloqueiam a aprovação da spec.
- Cada spec DEVE caber em uma a três semanas de trabalho solo; acima disso, DEVE ser dividida.
- Regras de negócio DEVEM ter ID `RN-NNN-MM`, e critérios de aceitação DEVEM usar o formato
  Dado/Quando/Então e citar a regra que verificam.
- Specs, planos, tarefas e mensagens de commit DEVEM ser escritos em português do Brasil.
- Commits que implementam regras DEVEM citar os IDs correspondentes.

Uma spec só está pronta quando:

- [ ] Todos os critérios de aceitação têm teste automatizado que passa
- [ ] Dados novos validados por schema
- [ ] Nenhuma regra implementada que não esteja na spec
- [ ] Jogado manualmente por 10 minutos sem erro
- [ ] Spec atualizada com o que mudou durante a implementação

## Governança

Esta constituição prevalece sobre o GDD, as specs, os planos e as demais práticas do projeto.

**Emendas**: alterar a constituição exige uma emenda com nova versão e justificativa escrita,
aprovada pelo responsável pelo projeto. A emenda DEVE indicar as specs e os documentos afetados. A
justificativa DEVE constar na mensagem do commit que a aplica.

**Versionamento** (semântico):

- MAJOR: remoção ou redefinição incompatível de princípio ou regra de governança.
- MINOR: princípio ou seção nova, ou ampliação relevante de uma existente.
- PATCH: esclarecimento ou correção de texto sem mudança de sentido.

**Conformidade**: todo plano DEVE verificar sua aderência aos princípios antes da implementação, e
toda revisão DEVE confirmá-la. Uma violação só é aceita se registrada e justificada no plano, com a
alternativa mais simples que foi rejeitada; caso contrário, corrige-se o plano ou propõe-se emenda.

**Version**: 1.0.0 | **Ratified**: 2026-12-22 | **Last Amended**: 2026-12-22
