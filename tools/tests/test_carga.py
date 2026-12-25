"""Avaliação do teste de carga (contracts/carga.md da spec 002), com relatórios simulados."""

import json

import pytest

import carga
import verificar

LIMITE_120 = 8333  # maior tempo inteiro, em microssegundos, dentro de 1/120 s
LIMITE_60 = 16666


def log(tempos=(1000,) * 100, extra="", **campos):
    relatorio = {
        "tempos_us": list(tempos),
        "ativos_min": 1000,
        "capacidade_inicio": 2048,
        "capacidade_fim": 2048,
        "processador": "CPU de teste",
        "video": "GPU de teste",
    } | campos
    return f"Godot Engine\n{extra}{carga.MARCA}{json.dumps(relatorio)}\n"


@pytest.fixture
def godot(monkeypatch):
    """Troca o Godot por uma resposta pronta e guarda como ele foi chamado."""

    class Falso:
        codigo, saida, chamadas = 0, log(), []

    falso = Falso()
    falso.chamadas = []

    def rodar(raiz, *argumentos, **opcoes):
        falso.chamadas.append((argumentos, opcoes))
        return falso.codigo, falso.saida

    monkeypatch.setattr(verificar, "localizar_godot", lambda: "godot")
    monkeypatch.setattr(verificar, "importar", lambda raiz: True)
    monkeypatch.setattr(verificar, "rodar_godot", rodar)
    return falso


def test_rn_002_24_passa_com_99_por_cento_no_limite(godot, capsys):
    godot.saida = log([LIMITE_120] * 99 + [50000])
    assert carga.main([]) == 0
    saida = capsys.readouterr().out
    for trecho in ("mediana", "p99", "pior", "50.00 ms", "99.00%", "CPU de teste", "GPU de teste"):
        assert trecho in saida


def test_rn_002_24_falha_com_menos_de_99_por_cento(godot, capsys):
    godot.saida = log([LIMITE_120] * 989 + [LIMITE_120 + 1] * 11)
    assert carga.main([]) == 1
    assert "98.90%" in capsys.readouterr().out


@pytest.mark.parametrize(
    "saida, motivo",
    [
        (log(ativos_min=999), "999"),
        (log(capacidade_fim=4096), "4096"),
        (log(extra="ERROR: algo quebrou\n"), "algo quebrou"),
        (log(extra="SCRIPT ERROR: nulo\n"), "nulo"),
        (log(tempos=[]), "nenhum quadro"),
        ("Godot Engine\n", "relatório"),
        (f"{carga.MARCA}{{cortado\n", "relatório"),
        (f"{carga.MARCA}{{}}\n", "relatório"),
    ],
    ids=["ativos", "capacidade", "erro", "erro_de_script", "vazio", "ausente", "cortado", "sem_campos"],
)
def test_rn_002_24_falha_e_diz_o_motivo(godot, capsys, saida, motivo):
    godot.saida = saida
    assert carga.main([]) == 1
    assert motivo in capsys.readouterr().out


def test_rn_002_24_falha_se_o_godot_falha(godot, capsys):
    godot.codigo = 1
    assert carga.main([]) == 1


def test_rn_002_24_falha_se_a_importacao_falha(godot, monkeypatch, capsys):
    monkeypatch.setattr(verificar, "importar", lambda raiz: False)
    assert carga.main([]) == 1
    assert not godot.chamadas


def test_rn_002_24_fps_muda_o_limite(godot, capsys):
    godot.saida = log([LIMITE_60] * 100)
    assert carga.main(["--fps", "60"]) == 0
    assert carga.main([]) == 1
    godot.saida = log([LIMITE_60 + 1] * 100)
    assert carga.main(["--fps", "60"]) == 1


def test_rn_002_24_mede_60_segundos_na_tela_ou_3600_quadros_sem_ela(godot, capsys):
    carga.main([])
    carga.main(["--sem-tela"])
    (com, opcoes_com), (sem, opcoes_sem) = godot.chamadas
    assert opcoes_com == {"sem_tela": False} and "--segundos=60" in com
    assert opcoes_sem == {"sem_tela": True} and "--quadros=3600" in sem
    for argumentos in (com, sem):
        # Um passo de jogo por quadro, sem espera pela tela (D2 em research.md).
        assert argumentos[argumentos.index("--fixed-fps") + 1] == "60"
        assert "--disable-vsync" in argumentos


def test_rn_002_24_sem_godot_o_codigo_e_2(monkeypatch, capsys):
    def ausente():
        raise verificar.NaoVerificavel("Godot não encontrado")

    monkeypatch.setattr(verificar, "localizar_godot", ausente)
    assert carga.main([]) == 2
    assert "não encontrado" in capsys.readouterr().out


@pytest.mark.parametrize("argumentos", [["--fps", "0"], ["--fps", "x"], ["--outra"]])
def test_rn_002_24_uso_incorreto_da_2(argumentos, capsys):
    with pytest.raises(SystemExit) as saida:
        carga.main(argumentos)
    assert saida.value.code == 2
