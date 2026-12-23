# Contrato: integração contínua e verificação local

## Workflow `.github/workflows/verificacao.yml`

- **Gatilhos**: push em qualquer branch e pull request (RN-001-16).
- **Job**: `verificacao`, em Linux, no container fixado por digest (RN-001-24). O nome é o da verificação
  exigida pelo ruleset; mudar um exige mudar o outro.
- **Passos**: preparar o ambiente e depois um passo por etapa: `ferramentas`, `dados`, `testes` e `cena`,
  com os comandos de [cli.md](./cli.md) (RN-001-19). Cada passo roda mesmo que outro tenha falhado
  (RN-001-17).
- **Permissões**: só leitura do conteúdo. Ações de terceiros fixadas por commit.
- **Limite de tempo**: 10 minutos.

## Ruleset `.github/rulesets/main.json`

- **Alvo**: `main`, com aplicação ativa.
- **Regra**: a verificação `verificacao` precisa ter passado, com o branch do pull request atualizado com a
  `main` (`strict_required_status_checks_policy: true`) (RN-001-18).
- **Isenções**: nenhuma, nem para administradores.
- **Aplicação**: importação manual, uma vez, em Settings → Rules → Rulesets, só depois de a primeira
  verificação passar na `main`.
- **Conferência**: `uv run pytest tools/tests -m remoto` consulta a API pública e confirma a regra ativa.

## Enviar um commit para a `main`

Com o ruleset ativo, a `main` recusa commits sem verificação aprovada. Sem abrir pull request:

```text
git push origin main:verificar      # dispara a verificação
                                    # aguardar `verificacao` passar no GitHub
git push origin main                # aceito: é o mesmo commit, já aprovado
git push origin --delete verificar
```

Se a verificação falhar, corrija, commite e repita o primeiro comando.

## Hook `.githooks/pre-push`

| Situação | Resultado |
| --- | --- |
| Todas as verificações passam no commit enviado | push segue |
| Alguma falha | push impedido, com o motivo (RN-001-20) |
| Falta `uv`, Godot ou a versão certa | push impedido, com o motivo |
| Commit anterior a esta feature, sem as ferramentas | push impedido, com o motivo |
| Push que só apaga branches ou tags | segue, sem verificar |
| Push de tag | verifica o commit apontado |
| Vários branches no mesmo push | verifica cada commit distinto |

Confere o último commit de cada branch enviado, como a integração contínua, e não cada commit
intermediário.

O `verificar.py` roda sem as variáveis do Git que apontam para o repositório (as listadas por
`git rev-parse --local-env-vars`, como `GIT_DIR`), para que os testes não ajam sobre o repositório real.
