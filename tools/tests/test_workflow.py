"""Configuração da integração contínua; o comportamento no GitHub é conferido pelo quickstart."""

import re

import pytest
import yaml

import verificar
from verificar import RAIZ


@pytest.fixture(scope="module")
def workflow():
    texto = (RAIZ / ".github/workflows/verificacao.yml").read_text(encoding="utf-8")
    return yaml.load(texto, Loader=yaml.BaseLoader)  # BaseLoader: `on` continua sendo texto


@pytest.fixture(scope="module")
def job(workflow):
    return workflow["jobs"]["verificacao"]


def test_rn_001_16_roda_em_todo_push_e_pull_request(workflow):
    # Sem filtros de branch ou de caminho.
    assert workflow["on"] == {"push": {"branches": ["**"]}, "pull_request": ""}
    assert "if" not in workflow["jobs"]["verificacao"]


def test_rn_001_24_roda_em_linux_com_container_fixado(job):
    assert job["runs-on"].startswith("ubuntu-")
    assert re.fullmatch(r"barichello/godot-ci@sha256:[0-9a-f]{64}", job["container"]["image"])


def test_rn_001_17_e_19_um_passo_por_etapa_com_o_comando_local(job):
    passos = {p["name"]: p for p in job["steps"] if "verificar.py" in p.get("run", "")}
    assert list(passos) == list(verificar.ETAPAS)
    for etapa, passo in passos.items():
        assert passo["run"] == f"uv run python tools/verificar.py {etapa}"
        assert "!cancelled()" in passo["if"]
        assert "continue-on-error" not in passo


def test_rn_001_17_falha_do_job_nao_e_ignorada(job):
    assert "continue-on-error" not in job
    assert int(job["timeout-minutes"]) == 10


def test_rn_001_16_permissoes_so_de_leitura(workflow, job):
    assert workflow["permissions"] == {"contents": "read"}
    assert "permissions" not in job


def test_rn_001_16_acoes_fixadas_por_commit(job):
    acoes = [p["uses"] for p in job["steps"] if "uses" in p]
    assert acoes
    assert all(re.fullmatch(r"[\w.-]+/[\w.-]+@[0-9a-f]{40}", acao) for acao in acoes)
