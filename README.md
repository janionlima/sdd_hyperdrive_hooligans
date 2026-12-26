# Hyperdrive Hooligans

Shmup de rolagem lateral com loop de survivors-like, em Godot 4. O design está em [docs/gdd.md](docs/gdd.md)
e as especificações, em [specs/](specs/).

## Pré-requisitos

- Git
- [uv](https://docs.astral.sh/uv/), que instala o Python e as dependências das ferramentas
- [Godot 4.7.2-stable](https://github.com/godotengine/godot/releases/tag/4.7.2-stable), exatamente essa versão, no
  `PATH` como `godot` ou indicado pela variável `GODOT_BIN`. No Windows, use o executável `_console.exe`:

  ```powershell
  [Environment]::SetEnvironmentVariable("GODOT_BIN", "C:\caminho\Godot_v4.7.2-stable_win64_console.exe", "User")
  ```

  Abra um terminal novo depois disso.

## Preparar um clone

```text
git clone https://github.com/janionlima/sdd_hyperdrive_hooligans.git
cd sdd_hyperdrive_hooligans
git config core.hooksPath .githooks
uv run python tools/verificar.py
```

O terceiro comando ativa, uma vez por clone, a verificação antes de cada push. O último roda todas as
verificações e deve terminar com cinco linhas `OK`.

## Jogar

Abra `project.godot` no Godot e pressione F5 ou, no PowerShell, sem abrir o editor:

```powershell
& $env:GODOT_BIN --path . --windowed --resolution 1280x720
```

| Comando | Ação |
| --- | --- |
| Setas ou WASD; analógico esquerdo ou direcional do controle | Mover a nave; o tiro é automático |
| F9 (só em desenvolvimento) | Causar dano à nave e mostrar o casco |

Ainda não há inimigos. Quando a nave é destruída, reabra o jogo para recomeçar.

## Verificar

| Comando | O que confere |
| --- | --- |
| `uv run python tools/verificar.py` | Tudo, como no GitHub |
| `uv run python tools/verificar.py ferramentas` | Testes das ferramentas |
| `uv run python tools/verificar.py dados` | JSON de `data/` contra os schemas (dispensa o Godot) |
| `uv run python tools/verificar.py testes` | Testes do jogo, sem abrir o editor |
| `uv run python tools/verificar.py cena` | Cena inicial sem erros |
| `uv run python tools/verificar.py carga` | 1.000 projéteis, sem tela, contra regressões grandes de desempenho |

O código de saída é 0 se tudo passou, 1 se algo falhou e 2 se não foi possível verificar.

### Medir o desempenho

`uv run python tools/carga.py` abre o jogo com 1.000 projéteis por 60 segundos e exige 99% dos quadros em até
1/120 s. Feche outros programas pesados e não minimize a janela. No Steam Deck, use `--fps 60`.

## Enviar para a `main`

A `main` do GitHub só aceita commits cuja verificação já passou, sem exceções. Sem abrir pull request:

```text
git push origin main:verificar      # dispara a verificação
                                    # aguarde `verificacao` passar no GitHub
git push origin main                # aceito: é o mesmo commit, já aprovado
git push origin --delete verificar
```

O hook confere o conteúdo do commit enviado; alterações sem commit não contam. O merge de um pull request
exige o branch atualizado com a `main`.
