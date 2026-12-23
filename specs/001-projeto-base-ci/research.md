# Pesquisa: Projeto base e integração contínua

**Data**: 2026-12-22. As medições foram feitas no Windows 11, com Godot 4.7.2-stable oficial (SHA-512
conferido), e repetidas em Linux, no container da decisão D5, em projetos descartáveis fora do
repositório.

## D1. Engine: Godot 4.7.2-stable

- **Decisão**: 4.7.2, como pedido, fixada nas ferramentas e no container.
- **Justificativa**: versão de correção, publicada em 2026-08-18.
- **Alternativa**: 4.8-stable, publicada em 2026-12-10. Muito recente; a troca futura deve ser explícita e
  passará pelos valores de referência do gerador (RN-001-23).

## D2. Framework de testes: gdUnit4 6.2.3

Medição dos dois no Godot 4.7.2, em modo headless:

| Cenário | Esperado | GUT 9.7.1 | gdUnit4 6.2.3 |
| --- | --- | --- | --- |
| Todos passam | sucesso | 0 ✅ | 0 ✅ |
| Um teste falha | falha | 1 ✅ | 100 ✅ |
| Um arquivo de teste não compila | falha | **0 ❌** | 105 ✅ |
| Nenhum teste encontrado | falha | **0 ❌** | **0 ❌** |
| Tempo da execução | | cerca de 3 s | cerca de 5 s |

No container Linux, o gdUnit4 deu os mesmos códigos nos quatro cenários. Sem testes, ele não gera o
relatório XML.

- **Decisão**: gdUnit4.
- **Justificativa**: com um arquivo que não compila, o GUT informou "All tests passed!", ou seja, um teste
  quebrado sumiria sem aviso, contra a RN-001-13. O gdUnit4 acusa. A falta de testes, que nenhum dos dois
  acusa, é tratada pela nossa ferramenta, que conta os testes no relatório XML.
- **Contra o gdUnit4**: 2 s mais lento e exige `--ignoreHeadlessMode`, um aviso de que entrada simulada não
  funciona sem tela. O aviso se deve ao Godot, não ao framework.
- **Alternativa**: GUT com leitura do log para achar erros de compilação. Funciona, mas a detecção
  dependeria do texto do log.
- **Distribuição**: copiado em `addons/gdUnit4` (1,8 MB), com a licença. Sem download durante a verificação,
  o que ajuda na repetibilidade (CS-001-04).

## D3. Validação de dados: Python com `jsonschema` 4.26

- **Decisão**: Python, JSON Schema draft 2020-12, com uma palavra-chave própria para referências.
- **Justificativa**: o Godot não traz suporte a JSON Schema. A biblioteca informa todos os erros com o
  caminho do campo. Testado: campo desconhecido, campo ausente e referência inexistente na mesma execução.
- **Alternativas**: validador em GDScript (reescrever parte da especificação); `check-jsonschema` pela linha
  de comando (não verifica referências, identificadores nem nomes de arquivo).
- **Consequência**: quando o jogo carregar dados, o princípio III pedirá validação também no carregamento.
  A spec que introduzir isso decide como fazê-la em GDScript.

## D4. Ambiente Python: `uv` com `uv.lock`

- **Decisão**: `uv run`, que cria o ambiente e instala as versões travadas no primeiro uso.
- **Justificativa**: um comando igual em Windows, Linux e container; já está instalado na máquina atual.
- **Alternativa**: `pip` com `venv`: mais passos manuais e ativação diferente por sistema.

## D5. Container: `barichello/godot-ci:4.7.2`, fixado por digest

- **Decisão**: `barichello/godot-ci@sha256:cdcca31e9194fd59a68a63f4b1b9c3981716819c520cd6f7966c5d72ca7246bd`.
- **Justificativa**: imagem difundida, com o Godot em `/usr/local/bin/godot` e Git. O Python vem pelo `uv`.
- **Contra**: 2,4 GB compactados, por incluir modelos de exportação e Android, que não usamos agora.
- **Alternativas**: imagem própria enxuta (mais uma coisa a manter; é o plano B se o tempo passar da meta);
  baixar o Godot direto no executor (mais leve, mas não é o container pedido).

- **Testado localmente**: Godot 4.7.2 presente; `uv` instala o Python 3.12 e roda a validação em cerca de
  10 s; importação do projeto em 31 s; verificações completas em cerca de 35 s. O Godot avisa que falta
  `libfontconfig.so.1`; o aviso é inofensivo em modo headless e não começa com `ERROR`.
- **Medido no GitHub**: a imagem fica pronta em 56 s; ver "Medições da implementação".

## D6. O código de saída do Godot não basta

- Medido, no Windows e no Linux: um erro de script em `_ready` da cena principal e um script com chamada inválida terminaram com
  código 0.
- **Decisão**: a etapa `cena` lê o log e falha com qualquer linha iniciada por `ERROR` ou `SCRIPT ERROR`.

## D7. Gerador aleatório: `RandomNumberGenerator` encapsulado

- **Decisão**: `SeededRng`, em `src/domain/`, com uma instância própria de `RandomNumberGenerator`.
- **Justificativa**: cada instância tem estado próprio, o que atende à RN-001-15. O algoritmo da engine pode
  mudar entre versões; os valores de referência acusam (RN-001-23).
- **Alternativa**: algoritmo próprio em GDScript: imune à engine, porém mais lento e desnecessário, já que a
  spec admite mudança explícita.
- **Confirmado**: a seed 12345 deu os mesmos 8 valores no Windows e no container Linux.

## D8. Verificação do commit enviado: `git archive`

- **Decisão**: exportar o commit para uma pasta temporária e verificar ali.
- **Justificativa**: não toca na pasta de trabalho e não deixa registro no repositório se for interrompida.
- **Alternativas**: `git stash` (altera a pasta de trabalho e pode gerar conflito); `git worktree` (deixa
  metadados se interrompido).

## D9. Bloqueio de merge: ruleset do GitHub

- O repositório é público, então rulesets estão disponíveis no plano gratuito. Hoje a `main` não tem
  nenhuma regra ativa (consulta à API pública).
- **Decisão**: ruleset versionado em `.github/rulesets/main.json`, importado pela interface do GitHub, que
  exige a verificação `verificacao` e o branch atualizado com a `main`, sem nenhuma isenção. Sem a segunda
  exigência, dois pull requests aprovados em separado poderiam gerar juntos uma `main` nunca verificada.
- **Consequência**: pela documentação do GitHub, o commit precisa ter a verificação aprovada antes de chegar
  ao branch protegido. Um commit novo vai primeiro a outro branch; aprovado, o mesmo commit vai à `main`.
- **Alternativa rejeitada**: isentar o administrador. Manteria o push direto sem espera, mas permitiria
  contornar o bloqueio.

## Medições da implementação

**2026-12-23**, com os 112 testes das ferramentas e os 6 do jogo:

| Onde | Tempo |
| --- | --- |
| Hook de pre-push no Windows, com exportação e importação do zero | 76 s |
| As quatro etapas no container Linux local, sem o download da imagem | cerca de 50 s |
| Primeira execução no GitHub, do início ao fim | 95 s, sendo 56 s da imagem e 27 s das quatro etapas |
| Clone novo no Windows, seguindo o `README.md`, com o cache do `uv` já preenchido | 78 s |

- A meta de 5 minutos no GitHub (CS-001-03) foi cumprida com folga, então a imagem enxuta não é necessária.
- O hook passa um pouco da meta de cerca de 1 minuto. No push da T039, levou 78 s.
- Os testes das ferramentas abrem o Godot várias vezes. Em 4 processos, com `pytest-xdist` e distribuição por
  `worksteal`, caíram de 75 s para 47 s. Sem ela, os testes lentos ficavam todos no mesmo processo.
- A sequência de referência do gerador é a mesma no Windows e no container.

## Fontes

- [Godot 4.7.2](https://github.com/godotengine/godot/releases/tag/4.7.2-stable)
- [GUT 9.7.1](https://github.com/bitwes/Gut/releases/tag/v9.7.1)
- [gdUnit4 6.2.3](https://github.com/godot-gdunit-labs/gdUnit4/releases/tag/v6.2.3)
- [Falhas que terminam em 0 no Godot headless](https://forum.godotengine.org/t/things-that-exit-0-in-godot-4-headless-even-though-they-failed-measured-reproducible/145990)
- [Imagem godot-ci](https://hub.docker.com/r/barichello/godot-ci)
- [Rulesets: criação e isenções](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository)
- [Regras disponíveis em rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)
- [Branches protegidos](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches)
