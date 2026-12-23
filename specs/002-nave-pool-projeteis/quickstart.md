# Roteiro de validação

Vale depois da implementação. Preparação do clone: [README.md](../../README.md). Formatos e códigos de saída
em [contracts/](./contracts/).

## Verificação automática

```text
uv run python tools/verificar.py
```

**Esperado**: cinco etapas `OK`, incluindo `carga`.

## Teste de carga no PC de referência

Feche outros programas pesados e não minimize a janela.

```text
uv run python tools/carga.py
```

**Esperado**: ao menos 99% dos quadros em até 1/120 s. Registre o resultado em `research.md` (RN-002-24).

## Jogando

Abra `project.godot` no Godot e pressione F5.

| # | Ação | Esperado |
| --- | --- | --- |
| 1 | Não tocar em nada | Tiros semitransparentes para a direita; fundo correndo para a esquerda (RN-002-15, 29, 31) |
| 2 | Mover com setas, WASD, direcional e analógico | 8 direções, mesma velocidade, parada imediata (RN-002-01, 02) |
| 3 | Encostar nas quatro bordas e deslizar | Nave sempre inteira na tela (RN-002-04) |
| 4 | Desconectar o controle com o analógico inclinado | A nave para; o teclado continua funcionando (RN-002-01) |
| 5 | Redimensionar a janela para uma proporção diferente | Mesma área, com barras (RN-002-05) |
| 6 | Pressionar F9 duas vezes seguidas | Só a primeira tira casco; a nave pisca e o ponto continua visível (RN-002-09, 12, 27) |
| 7 | Repetir F9 até o casco acabar | A nave some; os tiros já disparados seguem (RN-002-13, 14) |
| 8 | Trocar `velocidade` por `velocidad` em `data/ships/nave_inicial.json` e rodar | A partida não começa; a tela mostra os dois problemas (RN-002-26) |
| 9 | Mudar `cadencia_s` e `projeteis` em `laser_pulsante.json` e rodar | O tiro muda, sem alterar código (CS-002-04) |
| 10 | Jogar 10 minutos, com teclado e com controle | Nenhum erro no log (CS-002-02) |

Ao final, desfaça as alterações dos cenários 8 e 9.

## Steam Deck (pendente até o portão da etapa 2)

No modo desktop, com o repositório, o `uv` e o Godot 4.7.2 para Linux:

```text
uv run python tools/carga.py --fps 60
```
