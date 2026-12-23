"""Schemas da nave, da arma e do projétil, com as restrições de data-model.md da spec 002."""

import copy
import shutil

import pytest

from verificar import RAIZ

VALIDOS = {
    "ships/nave.json": {
        "id": "nave",
        "nome": "Nave",
        "velocidade": 400,
        "casco_max": 100,
        "invulnerabilidade_s": 1.5,
        "tamanho": {"largura": 90, "altura": 60},
        "hitbox_raio": 6,
        "arma_inicial": "arma",
    },
    "weapons/arma.json": {
        "id": "arma",
        "projetil": "tiro",
        "espacamento": 0,
        "niveis": [{"dano": 8, "cadencia_s": 0.5, "projeteis": 1}],
    },
    "projectiles/tiro.json": {"id": "tiro", "velocidade": 900, "raio": 8},
}


@pytest.fixture
def validar(dados):
    shutil.copytree(RAIZ / "data/schemas", dados.raiz / "data/schemas", dirs_exist_ok=True)

    def executar(*trocas):
        itens = copy.deepcopy(VALIDOS)
        for arquivo, caminho, valor in trocas:
            alvo = itens[arquivo]
            for parte in caminho[:-1]:
                alvo = alvo[parte]
            alvo[caminho[-1]] = valor
        for arquivo, conteudo in itens.items():
            dados.escrever(arquivo, conteudo)
        return {(p.arquivo, p.campo) for p in dados.problemas()}

    return executar


def test_rn_002_25_dados_validos_passam(validar):
    assert validar() == set()


def test_rn_002_25_quatro_problemas_em_uma_execucao(dados, validar):
    dados.escrever(
        "weapons/vazia.json", {"id": "vazia", "projetil": "tiro", "espacamento": 0, "niveis": []}
    )
    assert validar(
        ("ships/nave.json", ["arma_inicial"], "nada"),
        ("ships/nave.json", ["casco_max"], 0),
        ("weapons/arma.json", ["projetil"], "nada"),
    ) == {
        ("data/ships/nave.json", "$.arma_inicial"),
        ("data/ships/nave.json", "$.casco_max"),
        ("data/weapons/arma.json", "$.projetil"),
        ("data/weapons/vazia.json", "$.niveis"),
    }


@pytest.mark.parametrize(
    ("arquivo", "caminho", "valor"),
    [
        ("ships/nave.json", ["nome"], ""),
        ("ships/nave.json", ["velocidade"], 0),
        ("ships/nave.json", ["invulnerabilidade_s"], 0),
        ("ships/nave.json", ["tamanho", "largura"], 0),
        ("ships/nave.json", ["tamanho", "altura"], -1),
        ("ships/nave.json", ["hitbox_raio"], 0),
        ("weapons/arma.json", ["espacamento"], -1),
        ("weapons/arma.json", ["niveis", 0, "dano"], 0),
        ("weapons/arma.json", ["niveis", 0, "cadencia_s"], 0),
        ("weapons/arma.json", ["niveis", 0, "projeteis"], 0),
        ("weapons/arma.json", ["niveis", 0, "projeteis"], 1.5),
        ("projectiles/tiro.json", ["velocidade"], 0),
        ("projectiles/tiro.json", ["raio"], 0),
    ],
)
def test_rn_002_25_valor_fora_da_restricao_e_recusado(validar, arquivo, caminho, valor):
    campo = "$" + "".join(f"[{p}]" if isinstance(p, int) else f".{p}" for p in caminho)
    assert validar((arquivo, caminho, valor)) == {(f"data/{arquivo}", campo)}
