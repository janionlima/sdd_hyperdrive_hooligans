"""A etapa `cena` precisa ler o log: o Godot termina com 0 mesmo com erro de script."""

import pytest

import verificar
from verificar import etapa_cena

PROJETO = 'config_version=5\n[application]\nconfig/name="amostra"\n'
CENA = """[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://m.gd" id="1"]
[node name="M" type="Node2D"]
script = ExtResource("1")
"""


@pytest.fixture
def projeto(tmp_path):
    def criar(script, principal="res://m.tscn"):
        configuracao = PROJETO + (f'run/main_scene="{principal}"\n' if principal is not None else "")
        (tmp_path / "project.godot").write_text(configuracao, encoding="utf-8")
        (tmp_path / "m.tscn").write_text(CENA, encoding="utf-8")
        (tmp_path / "m.gd").write_text(script, encoding="utf-8")
        return tmp_path

    return criar


def test_rn_001_01_cena_sem_erros_passa(projeto):
    assert etapa_cena(projeto("extends Node2D\n"))


@pytest.mark.parametrize(
    "script",
    [
        "extends Node2D\nfunc _ready():\n\tvar n = null\n\tn.foo()\n",
        'extends Node2D\nfunc _ready():\n\tpush_error("algo deu errado")\n',
        "extends Node2D\nfunc _ready(:\n",
    ],
    ids=["erro_de_execucao", "push_error", "erro_de_sintaxe"],
)
def test_rn_001_01_erro_na_cena_falha(projeto, script, capfd):
    assert not etapa_cena(projeto(script))
    assert "ERROR" in capfd.readouterr().out


def test_rn_001_01_cena_principal_inexistente_falha(projeto):
    assert not etapa_cena(projeto("extends Node2D\n", "res://nao_existe.tscn"))


@pytest.mark.parametrize("principal", [None, ""])
def test_rn_001_01_projeto_sem_cena_principal_falha_sem_abrir_o_godot(
    projeto, principal, monkeypatch, capfd
):
    # Sem cena principal, o Godot abre uma janela de erro no Windows, mesmo com --headless.
    def nao_rodar(*_):
        raise AssertionError("o Godot não deveria ser aberto")

    monkeypatch.setattr(verificar, "rodar_godot", nao_rodar)
    assert not etapa_cena(projeto("extends Node2D\n", principal))
    assert "cena principal" in capfd.readouterr().out
