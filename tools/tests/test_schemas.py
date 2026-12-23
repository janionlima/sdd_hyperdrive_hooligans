import pytest

from conftest import esquema


def test_rn_001_07_schema_valido_passa(dados):
    dados.schema("a", {"n": {"type": "integer"}, "ref": {"type": "string", "x-referencia": "a"}})
    assert dados.problemas() == []


def objeto(**extra):
    return {"type": "object", "properties": {"x": {"type": "string"}}, **extra}


MALFORMADOS = {
    "json_malformado": "{",
    "nao_e_objeto": [],
    "invalido_no_draft": esquema("a", {"n": {"type": "inteiro"}}),
    "sem_x_pasta": {k: v for k, v in esquema("a").items() if k != "x-pasta"},
    "x_pasta_invalida": esquema("../fora"),
    "raiz_nao_objeto": esquema("a", type="array"),
    "id_nao_obrigatorio": esquema("a", required=[]),
    "raiz_aberta": esquema("a", additionalProperties=True),
    "objeto_aninhado_aberto": esquema("a", {"o": objeto()}),
    "objeto_aberto_em_lista": esquema("a", {"l": {"type": "array", "items": objeto()}}),
    "objeto_aberto_em_defs": esquema("a", **{"$defs": {"o": objeto()}}),
    "objeto_aberto_em_alternativa": esquema("a", {"o": {"anyOf": [objeto(), {"type": "null"}]}}),
    "objeto_sem_type": esquema("a", {"o": {"properties": {}}}),
    "campo_sem_tipo": esquema("a", {"o": {}}),
    "lista_sem_items": esquema("a", {"l": {"type": "array"}}),
    "referencia_sem_schema": esquema("a", {"r": {"type": "string", "x-referencia": "nada"}}),
    "referencia_que_nao_e_texto": esquema("a", {"r": {"type": "string", "x-referencia": 3}}),
}


@pytest.mark.parametrize("conteudo", MALFORMADOS.values(), ids=MALFORMADOS.keys())
def test_rn_001_07_schema_malformado_e_recusado(dados, conteudo):
    arquivo = dados.escrever("schemas/a.json", conteudo)
    problemas = dados.problemas()
    assert problemas
    assert {p.arquivo for p in problemas} == {arquivo}


def test_rn_001_07_pasta_com_dois_schemas_cita_os_dois(dados):
    um = dados.escrever("schemas/um.json", esquema("a"))
    dois = dados.escrever("schemas/dois.json", esquema("a"))
    assert {p.arquivo for p in dados.problemas()} == {um, dois}


def test_rn_001_07_ref_para_definicao_inexistente_e_recusada(dados):
    arquivo = dados.schema("a", {"o": {"$ref": "#/$defs/nada"}})
    dados.escrever("a/x.json", {"id": "x", "o": 1})
    assert [p.arquivo for p in dados.problemas()] == [arquivo]


def test_rn_001_07_propriedade_com_nome_de_palavra_chave_nao_confunde(dados):
    dados.schema("a", {"type": {"type": "string"}, "properties": {"type": "integer"}})
    assert dados.problemas() == []
