"""A ferramenta e o jogo devem apontar os mesmos problemas (contracts/validacao.md da spec 002).

O lado do jogo está em tests/domain/data_catalog_test.gd.
"""

import json

import pytest

from verificar import RAIZ

LISTA = json.loads((RAIZ / "tests/fixtures/paridade_validacao.json").read_text(encoding="utf-8"))


@pytest.mark.parametrize("caso", LISTA["casos"], ids=lambda caso: caso["nome"])
def test_rn_002_26_problemas_esperados(dados, caso):
    for caminho, texto in (LISTA["base"] | caso["arquivos"]).items():
        dados.escrever(caminho.removeprefix("data/"), texto)
    encontrados = {(p.arquivo, p.campo) for p in dados.problemas()}
    assert encontrados == {tuple(p) for p in caso["problemas"]}
