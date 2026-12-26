# Pesquisa: Nave do jogador e pool de projéteis

**Data**: 2026-12-23. As medições usaram o Godot 4.7.2-stable no PC de referência da spec (Windows 11,
Ryzen 5 3400G, RTX 3050), em projetos descartáveis fora do repositório.

## D1. Projéteis: listas compactas e um único `MultiMesh`

Medição com 1.000 projéteis em movimento, 1.800 quadros, com um passo de simulação por quadro:

| Forma | Sem tela: p99 | Com tela: mediana | Com tela: p99 | Pior quadro |
| --- | --- | --- | --- | --- |
| Listas + `MultiMesh` | 1,02 ms | 0,97 ms | **2,05 ms** | 3,16 ms |
| Um nó por projétil, movido por um laço central | 1,81 ms | 2,79 ms | 4,01 ms | 5,54 ms |
| Um nó por projétil, com script próprio | 1,65 ms | 2,95 ms | 5,77 ms | 8,53 ms |
| Listas + `_draw` com um círculo por projétil | 4,56 ms | 18,68 ms | 28,51 ms | 34,76 ms |

- **Decisão**: o sistema guarda posição, velocidade, raio e dano em `PackedFloat32Array`; a apresentação
  desenha tudo com um `MultiMeshInstance2D`.
- **Justificativa**: o limite da spec é 8,33 ms. As duas formas com nós também passam, mas gastam cerca do
  dobro, e ainda faltam 300 inimigos, efeitos e HUD. A separação entre estado e desenho segue as camadas.
- **Pool**: os ativos ocupam o início das listas. Liberar troca o projétil com o último ativo e diminui o
  contador; nada é criado nem destruído. "Criar" significa aumentar a capacidade (RN-002-20, 23).
- **Consequência para a 003**: a posição de um projétil na lista pode mudar entre passos; a colisão não deve
  guardar esse índice. Ela também terá de ser feita sobre as listas, e não com `Area2D`.
- **Limite da medição**: uma execução por forma, só com projéteis. O número definitivo é o do teste de carga.

## D2. Medir quadros: passo fixo, sem sincronismo, intervalo real

- **Problema**: sem limite de quadros, o jogo desenha centenas de quadros por passo de física. A maioria não
  teria simulação, e "99% dos quadros" passaria sem provar nada.
- **Decisão**: rodar com `--fixed-fps 60 --disable-vsync` e medir o tempo real entre quadros. Cada quadro
  contém exatamente um passo de 1/60 s (conferido: 1,00 passo por quadro) e não há espera pela tela. O
  intervalo inclui processador e vídeo.
- **Duração**: a medição que vale para a spec dura 60 segundos reais. A da verificação automática dura 3.600
  quadros, isto é, 60 segundos de jogo, em poucos segundos reais.
- **Alternativa**: os monitores internos do Godot. Não incluem o tempo da placa de vídeo.

## D3. Validação no carregamento: subconjunto de JSON Schema em GDScript

- **Decisão**: um validador que lê os mesmos arquivos de `data/schemas/` e aceita só as palavras-chave
  listadas em [contracts/validacao.md](./contracts/validacao.md). Uma palavra-chave desconhecida é problema,
  nunca é ignorada.
- **Justificativa**: o Godot não tem JSON Schema. Os schemas do projeto usam poucas palavras-chave, e a
  recusa das demais impede uma divergência silenciosa em relação ao Python.
- **Garantia de paridade**: uma lista única de amostras, lida pelo pytest e pelo gdUnit4. As duas validações
  devem apontar os mesmos arquivos e campos (CS-002-05).
- **Alternativas**: gerar código GDScript a partir dos schemas (mais uma etapa, e o arquivo gerado pode ficar
  desatualizado); checar os campos à mão em cada classe (duplicaria as regras do schema).

## D4. Leitor de JSON próprio, estrito

O `JSON` do Godot aceitou, nos testes: chave repetida, vírgula sobrando em objeto e lista, zero à esquerda
(`01`), `1.`, quebra de linha dentro de texto e `1e999` (vira infinito). Também informou linha 0 em todos os
erros.

- **Decisão**: um leitor estrito em GDScript, com linha e coluna do erro.
- **Justificativa**: a RN-002-26 exige as mesmas regras da spec 001, que recusa esses casos.
- **Correção no Python**: `json.loads` também aceita `1e999` como infinito, embora o contrato da 001 recuse
  `Infinity`. `validar_dados.py` passa a recusar, com amostra na lista de paridade.
- **Números**: o Godot lê todo número como decimal. "Inteiro" é um número sem parte fracionária, como no
  JSON Schema.

## D5. Entrada: três grupos de ações, combinados depois

- **Decisão**: ações separadas para teclado, direcional digital e analógico (`key_*`, `dpad_*`, `stick_*`).
  Cada grupo vira uma das 8 direções; as três são somadas eixo a eixo, e o sinal da soma é a direção final.
- **Justificativa**: em uma ação única, a tecla para a esquerda (força 1) venceria o analógico a meio curso
  para a direita (0,5), em vez de se anularem (RN-002-03).
- **Medido**: em modo headless, `Input.parse_input_event` seguido de `Input.flush_buffered_events` atualiza
  as ações de tecla, analógico e botão. O aviso do gdUnit4 não impede estes testes.
- **Desconexão**: ao receber `joy_connection_changed` com `false`, a entrada libera as ações do controle.
  `Input.action_release` zerou o analógico sem afetar a tecla. Falta conferir com um controle real.

## D6. Tela: `canvas_items` com proporção mantida

- **Medido**: em janelas de 1920×1080, 1280×800 (16:10) e 3440×1440, a área visível foi sempre 1920×1080,
  centralizada com barras.
- **Decisão**: manter a configuração atual, com a proporção `keep` (RN-002-05). É o padrão do Godot, e o editor
  remove a linha ao salvar `project.godot`; `play_area_test.gd` confere o comportamento.

## D7. Tempo: passo fixo de física, com regras que aceitam qualquer passo

- **Decisão**: o jogo avança em `_physics_process`, a 60 passos por segundo. As regras recebem o tempo decorrido
  por parâmetro, e os testes as conferem com passos de 1/30, 1/60 e 1/120.
- **Justificativa**: a taxa de quadros da tela não altera a simulação, o que também atende ao princípio VI.
- **Disparos entre passos**: o temporizador devolve há quanto tempo cada disparo deveria ter ocorrido, e o
  projétil nasce já avançado. Sem isso, disparos do mesmo passo sairiam sobrepostos.
- **Arredondamento**: 60 parcelas de 1/60 não somam exatamente 1. As comparações usam tolerância de um
  milionésimo de segundo.

## D8. Comando de depuração: ligado só em versão de desenvolvimento

- **Decisão**: tecla K, em um nó que só age se `OS.is_debug_build()`. O teste injeta esse valor, porque os
  testes sempre rodam em versão de desenvolvimento.
- **Justificativa**: ainda não há exportação do jogo; injetar o valor permite verificar a RN-002-28 agora.
- **Tecla**: era F9 até 2026-12-25. No editor do Godot, F9 suspende e retoma o jogo (F10 avança um quadro), e o
  dano aparecia como uma pausa.

## Resultado do teste de carga (T066)

Medido em 2026-12-25 com `uv run python tools/carga.py`, no PC de referência, em janela de 1920×1080:

| Medida | Valor |
| --- | --- |
| Quadros medidos | 26.993, em 60,0 s |
| Mediana | 2,08 ms |
| p99 | 3,71 ms |
| Pior quadro | 7,99 ms |
| Quadros em até 1/120 s (8,33 ms) | 100,00% |

- **Passou** (RN-002-24, CS-002-03). Ao menos 1.000 projéteis ativos em todos os quadros, e capacidade do pool
  constante.
- **Condição**: havia outros programas abertos, inclusive dois jogos e editores, ao contrário do que pede o
  quickstart. Isso só pode ter piorado o resultado; com a máquina livre, a folga tende a ser maior.
- **Pendente**: a medição no Steam Deck, obrigatória até o portão da etapa 2.

## Tempo do hook com a etapa `carga` (T070)

Medido em 2026-12-25, rodando `tools/pre_push.py` sobre o commit, sem enviar nada: **97 s**, contra 78 s na
spec 001. A etapa `carga` leva cerca de 12 s sozinha. A maior parte continua sendo a etapa `ferramentas`, com
cerca de 50 s. Acima da meta de cerca de 1 minuto; se incomodar, é por ela que se deve começar.
