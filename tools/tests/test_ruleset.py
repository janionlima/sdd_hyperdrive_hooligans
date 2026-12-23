import json
import re
import subprocess
import urllib.request

import pytest
import yaml

from verificar import RAIZ


def conferir_regra(regras):
    """A regra exige o job do workflow, com o branch atualizado com a main."""
    [regra] = [r for r in regras if r["type"] == "required_status_checks"]
    parametros = regra["parameters"]
    texto = (RAIZ / ".github/workflows/verificacao.yml").read_text(encoding="utf-8")
    [(identificador, job)] = yaml.safe_load(texto)["jobs"].items()
    exigidas = [v["context"] for v in parametros["required_status_checks"]]
    assert exigidas == [job.get("name", identificador)]
    assert parametros["strict_required_status_checks_policy"] is True


def test_rn_001_18_ruleset_protege_a_main_sem_isencoes():
    ruleset = json.loads((RAIZ / ".github/rulesets/main.json").read_text(encoding="utf-8"))
    assert ruleset["target"] == "branch"
    assert ruleset["enforcement"] == "active"
    assert ruleset["conditions"]["ref_name"] == {"include": ["refs/heads/main"], "exclude": []}
    assert ruleset["bypass_actors"] == []
    conferir_regra(ruleset["rules"])


@pytest.mark.remoto
def test_rn_001_18_regra_ativa_no_github():
    comando = ["git", "remote", "get-url", "origin"]
    origem = subprocess.run(comando, cwd=RAIZ, capture_output=True, text=True, check=True).stdout
    repositorio = re.search(r"github\.com[:/](.+?)(?:\.git)?$", origem.strip())[1]
    endereco = f"https://api.github.com/repos/{repositorio}/rules/branches/main"
    with urllib.request.urlopen(endereco, timeout=30) as resposta:
        conferir_regra(json.load(resposta))
