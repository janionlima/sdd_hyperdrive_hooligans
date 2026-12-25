"""Contrato de linha de comando do verificar.py (contracts/cli.md).

As etapas são simuladas: a etapa real `ferramentas` roda estes testes, e chamá-la criaria um laço.
"""

import subprocess
import sys

import pytest

import verificar
from verificar import Etapa, NaoVerificavel


@pytest.fixture
def rodadas():
    return []


@pytest.fixture
def godot_certo(monkeypatch):
    monkeypatch.setattr(verificar, "localizar_godot", lambda: "godot")


def etapa(rodadas, nome, resultado=True, usa_godot=False):
    def executar(raiz):
        rodadas.append(nome)
        if isinstance(resultado, Exception):
            raise resultado
        return resultado

    return Etapa(executar, usa_godot)


def test_rn_001_19_sem_argumento_roda_todas_na_ordem(rodadas, capsys):
    etapas = {n: etapa(rodadas, n) for n in ("a", "b", "c")}
    assert verificar.main([], etapas) == 0
    assert rodadas == ["a", "b", "c"]


def test_rn_001_19_com_argumento_roda_so_a_etapa(rodadas, capsys):
    etapas = {n: etapa(rodadas, n) for n in ("a", "b")}
    assert verificar.main(["b"], etapas) == 0
    assert rodadas == ["b"]


def test_rn_001_17_falha_nao_interrompe_e_e_identificada(rodadas, capsys):
    etapas = {
        "a": etapa(rodadas, "a", False),
        "b": etapa(rodadas, "b"),
        "c": etapa(rodadas, "c", False),
    }
    assert verificar.main([], etapas) == 1
    assert rodadas == ["a", "b", "c"]
    resumo = capsys.readouterr().out.splitlines()[-3:]
    assert resumo == ["a: FALHOU", "b: OK", "c: FALHOU"]


def test_rn_001_17_erro_inesperado_em_uma_etapa_e_falha(rodadas, capsys):
    etapas = {"a": etapa(rodadas, "a", RuntimeError("quebrou")), "b": etapa(rodadas, "b")}
    assert verificar.main([], etapas) == 1
    assert rodadas == ["a", "b"]
    assert "quebrou" in capsys.readouterr().out


def test_rn_001_17_nao_poder_verificar_prevalece_sobre_falha(rodadas, capsys):
    etapas = {
        "a": etapa(rodadas, "a", NaoVerificavel("falta algo")),
        "b": etapa(rodadas, "b", False),
    }
    assert verificar.main([], etapas) == 2
    saida = capsys.readouterr().out
    assert "falta algo" in saida
    assert saida.splitlines()[-2:] == ["a: FALHOU", "b: FALHOU"]


@pytest.mark.parametrize("caso", ["ausente", "versao_errada", "caminho_invalido"])
def test_rn_001_19_godot_inadequado_da_2_e_nao_impede_as_demais(
    rodadas, capsys, monkeypatch, tmp_path, caso
):
    if caso == "ausente":
        monkeypatch.delenv("GODOT_BIN", raising=False)
        monkeypatch.setenv("PATH", str(tmp_path))
    elif caso == "versao_errada":
        monkeypatch.setenv("GODOT_BIN", sys.executable)
    else:
        monkeypatch.setenv("GODOT_BIN", str(tmp_path / "nao_existe"))
    etapas = {
        "testes": etapa(rodadas, "testes", usa_godot=True),
        "dados": etapa(rodadas, "dados"),
    }
    assert verificar.main([], etapas) == 2
    assert rodadas == ["dados"]
    saida = capsys.readouterr().out
    assert "4.7.2" in saida
    assert saida.splitlines()[-2:] == ["testes: FALHOU", "dados: OK"]


def test_rn_001_19_so_a_etapa_dados_dispensa_o_godot():
    assert [n for n, e in verificar.ETAPAS.items() if not e.usa_godot] == ["dados"]


def test_rn_001_19_e_rn_002_24_etapas_na_ordem_do_contrato():
    assert list(verificar.ETAPAS) == ["ferramentas", "dados", "testes", "cena", "carga"]


@pytest.mark.parametrize("codigo, passou", [(0, True), (1, False)])
def test_rn_002_24_etapa_carga_usa_o_limite_de_regressao(monkeypatch, codigo, passou):
    chamadas = []

    def rodar(argumentos, raiz):
        chamadas.append(argumentos)
        return codigo

    monkeypatch.setattr(verificar, "rodar_python", rodar)
    assert verificar.etapa_carga(verificar.RAIZ) is passou
    assert chamadas[0][0].endswith("carga.py")
    assert chamadas[0][1:] == ["--fps", "60", "--sem-tela"]


def test_rn_002_24_carga_que_nao_pode_rodar_nao_e_falha(monkeypatch):
    monkeypatch.setattr(verificar, "rodar_python", lambda *_: 2)
    with pytest.raises(NaoVerificavel):
        verificar.etapa_carga(verificar.RAIZ)


def test_rn_001_19_etapa_desconhecida_e_uso_incorreto(capsys):
    with pytest.raises(SystemExit) as saida:
        verificar.main(["inexistente"], {"a": etapa([], "a")})
    assert saida.value.code == 2


def test_rn_001_19_saida_em_utf8():
    comando = [sys.executable, verificar.__file__, "--help"]
    saida = subprocess.run(comando, capture_output=True).stdout.decode("utf-8")
    assert "verificação" in saida
