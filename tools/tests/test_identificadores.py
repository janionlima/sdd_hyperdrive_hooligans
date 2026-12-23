def test_rn_001_08_id_repetido_em_subpastas_cita_os_dois(dados):
    dados.schema("a")
    um = dados.escrever("a/x/item_a.json", {"id": "item_a"})
    dois = dados.escrever("a/y/item_a.json", {"id": "item_a"})
    problemas = dados.problemas()
    assert {p.arquivo for p in problemas} == {um, dois}
    assert all("item_a" in p.motivo for p in problemas)


def test_rn_001_08_mesmo_id_em_tipos_diferentes_e_valido(dados):
    dados.schema("a")
    dados.schema("b")
    dados.escrever("a/item.json", {"id": "item"})
    dados.escrever("b/item.json", {"id": "item"})
    assert dados.problemas() == []


def test_rn_001_25_nome_diferente_do_id(dados):
    dados.schema("a")
    arquivo = dados.escrever("a/item_b.json", {"id": "item_a"})
    [problema] = dados.problemas()
    assert (problema.arquivo, problema.campo) == (arquivo, "$.id")
    assert "item_a" in problema.motivo


def test_rn_001_25_diferenca_so_de_maiusculas(dados):
    dados.schema("a")
    arquivo = dados.escrever("a/Item.json", {"id": "item"})
    assert [p.arquivo for p in dados.problemas()] == [arquivo]


def test_rn_001_25_lista_de_itens(dados):
    dados.schema("a")
    arquivo = dados.escrever("a/um.json", [{"id": "um"}, {"id": "dois"}])
    assert [p.arquivo for p in dados.problemas()] == [arquivo]
