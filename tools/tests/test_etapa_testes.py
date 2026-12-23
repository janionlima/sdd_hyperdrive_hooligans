"""A etapa `testes` em projetos temporários: o gdUnit4 termina com 0 quando não acha testes."""

import shutil
import time

import pytest

from verificar import RAIZ, etapa_testes, importar

PASSA = "extends GdUnitTestSuite\nfunc test_que_passa():\n\tassert_int(1).is_equal(1)\n"
FALHA = "extends GdUnitTestSuite\nfunc test_que_falha():\n\tassert_int(1).is_equal(2)\n"
NAO_COMPILA = "extends GdUnitTestSuite\nfunc test_quebrado(:\n"
PULADO = PASSA.replace("test_que_passa()", "test_pulado(do_skip := true)")


@pytest.fixture(scope="session")
def projeto_importado(tmp_path_factory, worker_id):
    """Importa o projeto uma única vez, compartilhada entre os processos do pytest."""
    pasta = tmp_path_factory.getbasetemp()
    if worker_id != "master":
        pasta = pasta.parent
    raiz, pronto = pasta / "gdunit_base", pasta / "gdunit_pronto"
    try:
        raiz.mkdir()
    except FileExistsError:
        limite = time.monotonic() + 120
        while not pronto.exists():
            assert time.monotonic() < limite, "a importação em outro processo não terminou"
            time.sleep(0.2)
    else:
        try:
            shutil.copytree(RAIZ / "addons", raiz / "addons")
            (raiz / "tests").mkdir()
            (raiz / "project.godot").write_text("config_version=5\n", encoding="utf-8")
            pronto.write_text("ok" if importar(raiz) else "falhou")
        finally:
            if not pronto.exists():
                pronto.write_text("falhou")
    assert pronto.read_text() == "ok"
    return raiz


@pytest.fixture
def projeto(projeto_importado, tmp_path):
    def criar(**arquivos):
        raiz = tmp_path / "projeto"
        shutil.copytree(projeto_importado, raiz)
        for nome, conteudo in arquivos.items():
            (raiz / "tests" / f"{nome}_test.gd").write_text(conteudo, encoding="utf-8")
        return raiz

    return criar


def test_rn_001_11_e_12_testes_que_passam_sem_tela(projeto, capfd):
    assert etapa_testes(projeto(ok=PASSA))
    assert "test_que_passa" in capfd.readouterr().out


def test_rn_001_12_teste_que_falha_e_identificado(projeto, capfd):
    assert not etapa_testes(projeto(ok=PASSA, mau=FALHA))
    assert "test_que_falha" in capfd.readouterr().out


def test_rn_001_13_nenhum_teste_falha_mesmo_com_relatorio_antigo(projeto):
    raiz = projeto()
    antigo = raiz / "reports" / "report_1" / "results.xml"
    antigo.parent.mkdir(parents=True)
    antigo.write_text('<testsuites tests="1" skipped="0"/>', encoding="utf-8")
    assert not etapa_testes(raiz)


def test_rn_001_13_todos_os_testes_pulados_falha(projeto):
    assert not etapa_testes(projeto(pulado=PULADO))


def test_rn_001_13_arquivo_que_nao_compila_falha(projeto, capfd):
    assert not etapa_testes(projeto(ok=PASSA, quebrado=NAO_COMPILA))
    assert "quebrado_test.gd" in capfd.readouterr().out
