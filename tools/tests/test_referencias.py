import pytest


@pytest.fixture
def fases(dados):
    dados.schema("chefes", {"vida": {"type": "integer"}})
    dados.schema("fases", {"chefe": {"type": ["string", "null"], "x-referencia": "chefes"}})
    return dados


def test_rn_001_05_referencia_existente_passa(fases):
    fases.escrever("chefes/sub/rei.json", {"id": "rei"})
    fases.escrever("fases/f1.json", {"id": "f1", "chefe": "rei"})
    assert fases.problemas() == []


def test_rn_001_05_referencia_inexistente_cita_arquivo_campo_e_valor(fases):
    arquivo = fases.escrever("fases/f1.json", {"id": "f1", "chefe": "chefe_inexistente"})
    [problema] = fases.problemas()
    assert (problema.arquivo, problema.campo) == (arquivo, "$.chefe")
    assert "chefe_inexistente" in problema.motivo


def test_rn_001_05_item_de_outro_tipo_nao_serve(fases):
    arquivo = fases.escrever("fases/f1.json", {"id": "f1", "chefe": "f1"})
    assert [p.arquivo for p in fases.problemas()] == [arquivo]


def test_rn_001_05_nulo_permitido_nao_e_conferido(fases):
    fases.escrever("fases/f1.json", {"id": "f1", "chefe": None})
    assert fases.problemas() == []


def test_rn_001_05_alvo_invalido_ainda_conta_como_existente(fases):
    alvo = fases.escrever("chefes/rei.json", {"id": "rei", "vida": "muita"})
    fases.escrever("fases/f1.json", {"id": "f1", "chefe": "rei"})
    assert [p.arquivo for p in fases.problemas()] == [alvo]


def test_rn_001_05_referencia_dentro_de_lista(dados):
    dados.schema("a", {"l": {"type": "array", "items": {"type": "string", "x-referencia": "a"}}})
    dados.escrever("a/um.json", {"id": "um", "l": ["um", "nada"]})
    [problema] = dados.problemas()
    assert problema.campo == "$.l[1]"
