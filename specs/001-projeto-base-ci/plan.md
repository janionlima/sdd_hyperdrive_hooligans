# Plano de Implementação: Projeto base e integração contínua

**Spec**: [spec.md](./spec.md) (aprovada em 2026-12-22) | **Data**: 2026-12-22 | **Branch**: `main`

**Status**: Aprovado em 2026-12-22; revisado em 2026-12-23, após a análise

## Resumo

Projeto Godot 4.7.2 vazio, nas camadas do GDD, com um gerador aleatório de domínio testado em gdUnit4.
Uma ferramenta em Python valida os dados e orquestra todas as verificações por um único comando, usado
do mesmo jeito em três lugares: à mão, no hook de pre-push e no GitHub Actions. As decisões e as medições
que as sustentam estão em [research.md](./research.md).

## Contexto Técnico

**Linguagens**: GDScript (jogo e testes do jogo); Python 3.12 ou superior (só ferramentas, em `tools/`)

**Dependências**: Godot 4.7.2-stable; gdUnit4 6.2.3, versionado em `addons/`; `jsonschema` 4.26; `uv` com
versões travadas em `uv.lock`; `pytest`, `pytest-xdist` e `PyYAML` só para testar as ferramentas

**Armazenamento**: arquivos JSON em `data/`

**Testes**: gdUnit4 em modo headless para o jogo; pytest para as ferramentas

**Plataformas**: Windows (desenvolvimento) e Linux (integração contínua)

**Tipo de projeto**: jogo desktop com ferramentas de linha de comando

**Metas**: resultado da integração contínua em até 5 minutos (CS-001-03); verificação local em cerca de
1 minuto, para que o hook não incentive a ser pulado

**Restrições**: a verificação local não altera a pasta de trabalho nem o repositório

**Escala**: um schema e um dado agora; centenas de arquivos de dados no jogo completo

## Verificação da Constituição

*Conferida antes da pesquisa e de novo depois do desenho.*

| Princípio | Situação | Como o plano atende |
| --- | --- | --- |
| I. Spec antes de código | ✅ | Spec aprovada; os itens abaixo derivam das RN-001-01 a RN-001-25 |
| II. Camadas | ✅ | `SeededRng` no Domínio; cena inicial na Apresentação, sem estado de jogo |
| III. Orientado a dados | ✅ com adiamento | Validação na integração contínua e local. A do carregamento fica para a primeira spec que carregar dados, como a spec aprovada registra |
| IV. Domínio sem engine | ✅ | `SeededRng` herda de `RefCounted`, não de `Node`, e não depende de cenas |
| V. Teste por critério | ⚠️ Justificado | Toda regra tem teste automatizado; nas RN-001-16, 17 e 18, ele confere a configuração, não o comportamento do GitHub; ver "Complexidade" |
| VI. Determinismo | ✅ | Gerador próprio por seed, com valores de referência |
| VII. Desempenho | Não se aplica | Ainda não há entidades na tela |
| VIII. Legibilidade | Não se aplica | Ainda não há projéteis |
| Restrição: GDScript | ⚠️ Justificado | Python fora do jogo; ver "Complexidade" |

Resultado: sem violação não justificada.

## Estrutura do Projeto

### Documentação

```text
specs/001-projeto-base-ci/
├── spec.md
├── plan.md
├── research.md          # decisões e medições
├── data-model.md        # schema do colecionável e convenções
├── quickstart.md        # roteiro de validação
├── contracts/
│   ├── cli.md           # comandos e códigos de saída
│   ├── schemas.md       # convenções dos schemas
│   └── ci.md            # workflow, ruleset e hook
└── tasks.md             # criado por /speckit-tasks
```

### Código

```text
project.godot                     # cena principal: src/presentation/main.tscn
pyproject.toml, uv.lock           # dependências das ferramentas
.gitattributes, .gitignore        # LF em todo texto; ignora .godot/, .venv/ e reports/
addons/gdUnit4/                   # 6.2.3, com a licença
src/
├── domain/seeded_rng.gd
├── presentation/main.tscn
└── systems/  behaviors/  platform/
data/
├── schemas/collectible.json
├── collectibles/hyperdrive_cell.json
└── enemies/  weapons/  upgrades/  stages/  achievements/
tests/
├── domain/seeded_rng_test.gd
├── systems/main_scene_test.gd
└── simulation/
tools/                            # com .gdignore, para o Godot não importar
├── verificar.py                  # orquestra as etapas
├── validar_dados.py              # validação de data/
├── pre_push.py                   # verifica o commit enviado
└── tests/                        # pytest, com amostras inválidas geradas em pasta temporária
.githooks/pre-push
.github/
├── workflows/verificacao.yml
└── rulesets/main.json
```

Pastas vazias recebem `.gitkeep`.

**Decisão de estrutura**: segue o GDD. `tools/`, `addons/`, `.githooks/` e `.github/` são acréscimos de
infraestrutura e não fazem parte das camadas do jogo.

## Desenho

**Verificação (`tools/verificar.py`)**: etapas `ferramentas`, `dados`, `testes` e `cena`. Sem argumento,
roda todas, mesmo que uma falhe, e termina com um resumo. Todas as etapas, menos `dados`, exigem o Godot
4.7.2, achado por `GODOT_BIN` ou pelo `PATH`; versão diferente é falha, porque pode mudar a sequência do
gerador.

- `dados`: chama a validação.
- `testes`: importa o projeto e roda o gdUnit4 em `tests/`. Só passa com código 0 **e** ao menos um teste
  no relatório XML; sem relatório também é falha, porque o gdUnit4 termina em sucesso, e sem gerá-lo,
  quando não há testes (RN-001-13).
- `cena`: roda o jogo por alguns quadros e lê o log. Qualquer `ERROR` ou `SCRIPT ERROR` no início da linha é falha, porque o
  Godot termina em sucesso mesmo com erro de script (RN-001-01).
- `ferramentas`: roda o pytest, exceto os testes marcados `remoto`.

**Validação (`tools/validar_dados.py`)**: em quatro passos, acumulando problemas (RN-001-09): ler os
schemas; ler os dados; montar o índice de identificadores por tipo; validar cada item e suas referências.
Cada schema declara a própria pasta, então um tipo novo não exige código. Detalhes em
[contracts/schemas.md](./contracts/schemas.md).

**Verificação local (`tools/pre_push.py`)**: para cada commit enviado, exporta o conteúdo com `git archive`
para uma pasta temporária e roda ali o `verificar.py` do próprio commit. Assim, nada na pasta de trabalho
é lido nem alterado (RN-001-20). O `verificar.py` recebe um ambiente sem as variáveis do Git que apontam para
o repositório, como `GIT_DIR`, para que os testes não ajam sobre ele.

**Integração contínua**: um job, `verificacao`, em container com Godot 4.7.2, com um passo por etapa. Cada
passo roda mesmo que o anterior falhe, então todas as falhas aparecem (RN-001-17).

## Cobertura das Regras

| Regra | Onde se verifica |
| --- | --- |
| RN-001-01 | Etapa `cena`; `tests/systems/main_scene_test.gd`; pytest com uma cena que falha |
| RN-001-02 | pytest: estrutura de pastas |
| RN-001-03 a 10, 22, 25 | pytest: validação com amostras geradas; etapa `dados` no repositório |
| RN-001-11 a 13 | pytest: etapa `testes` em projetos com teste que passa, que falha, sem testes e com arquivo que não compila |
| RN-001-14, 15, 23 | gdUnit4: `tests/domain/seeded_rng_test.gd` |
| RN-001-16, 17, 19, 24 | pytest: gatilhos, container e comandos do workflow; confirmação no GitHub pelo quickstart |
| RN-001-18 | pytest: conteúdo do ruleset; teste `remoto`: regra ativa na `main`, pela API pública |
| RN-001-20, 21 | pytest: push real entre repositórios temporários, com o hook ativado |

## Riscos

| Risco | Mitigação |
| --- | --- |
| Commit novo enviado direto à `main` é sempre recusado, porque ainda não tem verificação | Fluxo em dois envios, documentado em [contracts/ci.md](./contracts/ci.md) |
| Ruleset ativo antes de o workflow funcionar travaria a `main` | Ativar só depois da primeira verificação aprovada |
| Imagem do container tem cerca de 2,4 GB compactada | O tempo de download no GitHub só será conhecido na primeira execução; as verificações em si levaram cerca de 35 s no container. Se passar de 5 minutos, trocar por imagem enxuta própria |
| Imagem mantida por terceiros | Fixada por digest, não só por tag |
| Entrada simulada não funciona em testes headless | Limitação do Godot, sem efeito nesta spec; tratar na 002 |

## Decisões tomadas na revisão

- **2026-12-22**: ninguém é isento do bloqueio da `main`, nem o administrador. A RN-001-18 foi ajustada: o
  push direto só é aceito para commits já verificados.
- **2026-12-23** (após a análise): um pull request só é mesclado com o branch atualizado com a `main`, para que
  a combinação dos dois também tenha sido verificada (RN-001-18).

## Complexidade

| Desvio | Por que é necessário | Alternativa mais simples rejeitada |
| --- | --- | --- |
| Python além de GDScript | JSON Schema completo, com mensagens precisas, e orquestração fora do Godot | Validador em GDScript: exigiria escrever e manter um subconjunto de JSON Schema |
| Testes das RN-001-16, 17 e 18 conferem a configuração (workflow, ruleset e regra ativa pela API); o comportamento do GitHub é confirmado à mão, pelos cenários 4 a 7 do quickstart | Provar o bloqueio exige enviar commits e abrir pull requests no repositório real | Teste automático de ponta a ponta no GitHub: exigiria uma credencial com escrita e criaria pull requests a cada execução |
| Verificar mais que o código de saída do Godot e do gdUnit4 | Medido: erros de script e execução sem testes terminam em sucesso | Confiar no código de saída aprovaria falhas |
