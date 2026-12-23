import subprocess
import sys

import validar_dados
import verificar
from verificar import RAIZ


def rodar(raiz):
    comando = [sys.executable, validar_dados.__file__, "--raiz", str(raiz)]
    processo = subprocess.run(comando, capture_output=True)
    return processo.returncode, processo.stdout.decode("utf-8").splitlines()


def tres_problemas(dados):
    dados.schema("a", {"n": {"type": "integer"}}, ["n"])
    dados.escrever("a/z.json", {"id": "z"})
    dados.escrever("a/b.json", "{")
    dados.escrever("c/d.json", {"id": "d"})


def test_rn_001_09_todos_os_problemas_em_uma_execucao(dados):
    tres_problemas(dados)
    codigo, linhas = rodar(dados.raiz)
    assert codigo == 1
    assert [linha.split(": ")[0] for linha in linhas[:3]] == [
        "data/a/b.json",
        "data/a/z.json",
        "data/c/d.json",
    ]
    assert linhas[1].startswith("data/a/z.json: $.n: ")
    assert all(linha.split(": ")[-1] for linha in linhas[:3])
    assert linhas[3] == "Arquivos conferidos: 3. Problemas: 3."


def test_rn_001_09_relato_estavel(dados):
    tres_problemas(dados)
    assert rodar(dados.raiz) == rodar(dados.raiz)


def test_rn_001_09_sem_pasta_data_nao_da_para_verificar(tmp_path):
    assert rodar(tmp_path)[0] == 2


def test_rn_001_10_repositorio_tem_ao_menos_um_schema_e_um_dado():
    # Se são válidos, quem diz é a etapa `dados`: um dado inválido deve aparecer só nela (RN-001-17).
    assert validar_dados.validar(RAIZ).conferidos >= 1
    assert list((RAIZ / "data" / "schemas").glob("*.json"))


def test_rn_001_19_etapa_dados_reflete_a_validacao(dados):
    etapa = verificar.ETAPAS["dados"].executar
    dados.schema("a")
    dados.escrever("a/um.json", {"id": "um"})
    assert etapa(dados.raiz)
    dados.escrever("a/dois.json", {"id": "outro"})
    assert not etapa(dados.raiz)
