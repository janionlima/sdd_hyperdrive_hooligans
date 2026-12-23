import json
from pathlib import Path

import pytest

import validar_dados


def esquema(pasta, propriedades=None, obrigatorios=(), **extra):
    """Schema mínimo que segue contracts/schemas.md."""
    return {
        "$schema": "https://json-schema.org/draft/2020-12/schema",
        "x-pasta": pasta,
        "type": "object",
        "additionalProperties": False,
        "required": ["id", *obrigatorios],
        "properties": {"id": {"type": "string"}, **(propriedades or {})},
        **extra,
    }


class Dados:
    """Uma pasta `data/` temporária e a validação sobre ela."""

    def __init__(self, raiz: Path):
        self.raiz = raiz
        (raiz / "data" / "schemas").mkdir(parents=True)

    def escrever(self, caminho, conteudo):
        arquivo = self.raiz / "data" / caminho
        arquivo.parent.mkdir(parents=True, exist_ok=True)
        texto = conteudo if isinstance(conteudo, str) else json.dumps(conteudo)
        arquivo.write_text(texto, encoding="utf-8")
        return f"data/{caminho}"

    def schema(self, pasta, propriedades=None, obrigatorios=(), **extra):
        conteudo = esquema(pasta, propriedades, obrigatorios, **extra)
        return self.escrever(f"schemas/{pasta}.json", conteudo)

    def validar(self):
        return validar_dados.validar(self.raiz)

    def problemas(self):
        return self.validar().problemas


@pytest.fixture
def dados(tmp_path):
    return Dados(tmp_path)
