import pytest

ANINHADO = {
    "o": {
        "type": "object",
        "additionalProperties": False,
        "properties": {"x": {"type": "string"}},
    }
}


def test_rn_001_03_cada_dado_e_conferido_contra_o_schema_do_seu_tipo(dados):
    dados.schema("a", {"n": {"type": "integer"}}, ["n"])
    dados.schema("b", {"t": {"type": "string"}}, ["t"])
    dados.escrever("a/um.json", {"id": "um", "n": 1})
    dados.escrever("b/sub/dois.json", {"id": "dois", "t": "x"})
    dados.escrever("b/.gitkeep", "")
    resultado = dados.validar()
    assert resultado.problemas == []
    assert resultado.conferidos == 2


def test_rn_001_03_pasta_de_tipo_vazia_e_valida(dados):
    dados.escrever("a/.gitkeep", "")
    assert dados.problemas() == []


def test_rn_001_04_campo_obrigatorio_ausente(dados):
    dados.schema("a", {"n": {"type": "integer"}, "m": {"type": "integer"}}, ["n", "m"])
    arquivo = dados.escrever("a/um.json", {"id": "um"})
    assert [(p.arquivo, p.campo) for p in dados.problemas()] == [(arquivo, "$.m"), (arquivo, "$.n")]


@pytest.mark.parametrize(
    "regra, valor",
    [
        ({"type": "integer"}, "texto"),
        ({"type": "integer"}, True),
        ({"type": "integer", "minimum": 1}, 0),
        ({"enum": ["comum", "raro"]}, "lendario"),
        ({"type": "string", "pattern": "^a$"}, "b"),
        ({"anyOf": [{"type": "string"}, {"type": "null"}]}, 7),
    ],
)
def test_rn_001_04_valor_fora_da_regra_cita_campo_e_valor(dados, regra, valor):
    dados.schema("a", {"n": regra})
    arquivo = dados.escrever("a/um.json", {"id": "um", "n": valor})
    [problema] = dados.problemas()
    assert (problema.arquivo, problema.campo) == (arquivo, "$.n")
    assert str(valor).lower() in problema.motivo.lower()


def test_rn_001_22_campo_desconhecido_na_raiz(dados):
    dados.schema("a")
    arquivo = dados.escrever("a/um.json", {"id": "um", "raridde": "raro"})
    [problema] = dados.problemas()
    assert (problema.arquivo, problema.campo) == (arquivo, "$.raridde")


def test_rn_001_22_campo_desconhecido_aninhado(dados):
    dados.schema("a", ANINHADO)
    arquivo = dados.escrever("a/um.json", {"id": "um", "o": {"x": "y", "raridde": 1}})
    [problema] = dados.problemas()
    assert (problema.arquivo, problema.campo) == (arquivo, "$.o.raridde")


def test_rn_001_06_malformado_e_sem_schema_tem_motivos_distintos(dados):
    dados.schema("a")
    malformado = dados.escrever("a/um.json", "{")
    sem_schema = dados.escrever("b/dois.json", {"id": "dois"})
    motivos = {p.arquivo: p.motivo for p in dados.problemas()}
    assert set(motivos) == {malformado, sem_schema}
    assert motivos[malformado] != motivos[sem_schema]


@pytest.mark.parametrize(
    "texto", ['{"id": "um", "id": "um"}', '{"id": "um", "n": NaN}', '{"id": "um", "n": -Infinity}']
)
def test_rn_001_06_json_ambiguo_e_recusado(dados, texto):
    dados.schema("a", {"n": {"type": "number"}})
    arquivo = dados.escrever("a/um.json", texto)
    assert [p.arquivo for p in dados.problemas()] == [arquivo]


def test_rn_001_06_texto_que_nao_e_utf8_e_recusado(dados):
    dados.schema("a")
    arquivo = dados.escrever("a/um.json", "")
    (dados.raiz / arquivo).write_bytes(b'{"id": "\xff"}')
    assert [p.arquivo for p in dados.problemas()] == [arquivo]


def test_rn_001_06_arquivo_solto_em_data_e_recusado(dados):
    arquivo = dados.escrever("solto.json", {"id": "solto"})
    assert [p.arquivo for p in dados.problemas()] == [arquivo]


def test_rn_001_06_extensao_em_maiusculas_nao_e_ignorada(dados):
    arquivo = dados.escrever("b/um.JSON", {"id": "um"})
    assert [p.arquivo for p in dados.problemas()] == [arquivo]
