"""Valida os dados do jogo em `data/` contra os schemas de `data/schemas/`.

Convenções dos schemas: specs/001-projeto-base-ci/contracts/schemas.md
"""

import argparse
import json
import math
import re
import sys
from collections import defaultdict
from collections.abc import Iterator
from pathlib import Path
from typing import Any, NamedTuple

from jsonschema import Draft202012Validator, SchemaError, ValidationError, validators
from referencing import Registry
from referencing.exceptions import Unresolvable
from referencing.jsonschema import DRAFT202012

RAIZ = Path(__file__).resolve().parent.parent

# Palavras-chave do JSON Schema que contêm outros schemas.
SUBSCHEMA = ("items", "contains", "not", "if", "then", "else", "propertyNames",
             "unevaluatedItems", "unevaluatedProperties", "additionalProperties")
LISTA_DE_SUBSCHEMAS = ("allOf", "anyOf", "oneOf", "prefixItems")
MAPA_DE_SUBSCHEMAS = ("properties", "patternProperties", "dependentSchemas", "$defs")
# Posições que descrevem um valor do dado; as demais só acrescentam condições.
DESCREVE_VALOR = ("items", "prefixItems", "properties", "patternProperties")
DEFINE_TIPO = ("type", "$ref", "enum", "const", "allOf", "anyOf", "oneOf")


class Problema(NamedTuple):
    arquivo: str
    campo: str
    motivo: str

    def __str__(self) -> str:
        return ": ".join(parte for parte in self if parte)


class Resultado(NamedTuple):
    conferidos: int
    problemas: list[Problema]


class Item(NamedTuple):
    arquivo: str
    pasta: str
    conteudo: dict


def ler_json(caminho: Path) -> Any:
    """Lê um JSON estrito; lança ValueError com o motivo em português."""

    def sem_repeticao(pares: list[tuple[str, Any]]) -> dict:
        objeto = {}
        for chave, valor in pares:
            if chave in objeto:
                raise ValueError(f"chave repetida no mesmo objeto: '{chave}'")
            objeto[chave] = valor
        return objeto

    def constante(nome: str) -> None:
        raise ValueError(f"valor não permitido em JSON: {nome}")

    def decimal(texto: str) -> float:
        valor = float(texto)
        if math.isinf(valor):
            raise ValueError(f"número grande demais: {texto}")
        return valor

    try:
        texto = caminho.read_text(encoding="utf-8")
        return json.loads(
            texto, object_pairs_hook=sem_repeticao, parse_constant=constante, parse_float=decimal
        )
    except UnicodeDecodeError as erro:
        raise ValueError("o arquivo não está em UTF-8") from erro
    except json.JSONDecodeError as erro:
        raise ValueError(f"JSON malformado na linha {erro.lineno}, coluna {erro.colno}") from erro
    except RecursionError as erro:
        raise ValueError("JSON com aninhamento excessivo") from erro
    except OSError as erro:
        raise ValueError(f"o arquivo não pôde ser lido: {erro.strerror}") from erro


def arquivos_json(pasta: Path) -> list[Path]:
    return sorted(a for a in pasta.rglob("*") if a.is_file() and a.suffix.lower() == ".json")


# --- Schemas (RN-001-07) ---


def percorrer(schema: Any, campo: str = "$", valor: bool = True) -> Iterator[tuple[str, Any, bool]]:
    """Visita o schema e seus subschemas; `valor` diz se a posição descreve um valor do dado."""
    yield campo, schema, valor
    if not isinstance(schema, dict):
        return
    for palavra, conteudo in schema.items():
        local = f"{campo}.{palavra}"
        # Uma alternativa descreve um valor sempre que o schema que a contém descreve.
        filho = palavra in DESCREVE_VALOR or (valor and palavra in ("anyOf", "oneOf"))
        if palavra in SUBSCHEMA and isinstance(conteudo, dict):
            yield from percorrer(conteudo, local, filho)
        elif palavra in SUBSCHEMA and palavra in DESCREVE_VALOR:
            yield local, conteudo, filho
        elif palavra in LISTA_DE_SUBSCHEMAS:
            for i, subschema in enumerate(conteudo):
                yield from percorrer(subschema, f"{local}[{i}]", filho)
        elif palavra in MAPA_DE_SUBSCHEMAS:
            for nome, subschema in conteudo.items():
                yield from percorrer(subschema, f"{local}.{nome}", filho)


def tipos(schema: dict) -> list[str]:
    declarado = schema.get("type", [])
    return declarado if isinstance(declarado, list) else [declarado]


def problemas_das_convencoes(schema: dict) -> Iterator[tuple[str, str]]:
    """Confere um schema já válido no draft 2020-12; devolve pares (campo, motivo)."""
    pasta = schema.get("x-pasta")
    if not isinstance(pasta, str) or not re.fullmatch(r"[a-z0-9_]+", pasta) or pasta == "schemas":
        yield "$.x-pasta", f"deve ser o nome de uma pasta de tipo em data/: {pasta!r}"
    if schema.get("type") != "object":
        yield "$.type", "a raiz deve ser um objeto"
    if "id" not in schema.get("required", []) or "id" not in schema.get("properties", {}):
        yield "$.required", "'id' deve ser declarado e obrigatório"

    resolvedor = Registry().with_resource("", DRAFT202012.create_resource(schema)).resolver()
    for campo, parte, descreve_valor in percorrer(schema):
        if not isinstance(parte, dict):
            if descreve_valor and parte is not False:
                yield campo, "aceita qualquer valor; declare o tipo"
            continue
        if descreve_valor and not any(palavra in parte for palavra in DEFINE_TIPO):
            yield campo, "aceita qualquer valor; declare o tipo"
        if "object" in tipos(parte) and parte.get("additionalProperties") is not False:
            yield campo, "todo objeto deve declarar \"additionalProperties\": false"
        if "array" in tipos(parte) and "items" not in parte:
            yield campo, "toda lista deve declarar 'items'"
        if "$ref" in parte:
            try:
                resolvedor.lookup(parte["$ref"])
            except Unresolvable:
                yield f"{campo}.$ref", f"definição inexistente no schema: '{parte['$ref']}'"


def ler_schemas(raiz: Path) -> tuple[dict[str, dict | None], list[Problema]]:
    """Devolve o schema de cada pasta de tipo, ou None quando ele está malformado."""
    problemas = []
    lidos: dict[str, dict] = {}
    for caminho in arquivos_json(raiz / "data" / "schemas"):
        arquivo = caminho.relative_to(raiz).as_posix()
        try:
            schema = ler_json(caminho)
            if not isinstance(schema, dict):
                raise ValueError("o schema deve ser um objeto")
        except ValueError as erro:
            problemas.append(Problema(arquivo, "", str(erro)))
            continue
        lidos[arquivo] = schema

    por_pasta = defaultdict(list)
    for arquivo, schema in lidos.items():
        if isinstance(schema.get("x-pasta"), str):
            por_pasta[schema["x-pasta"]].append(arquivo)

    for arquivo, schema in lidos.items():
        try:
            Draft202012Validator.check_schema(schema)
        except SchemaError as erro:
            motivo = f"não é um JSON Schema 2020-12 válido: {traduzir(erro)}"
            problemas.append(Problema(arquivo, erro.json_path, motivo))
            continue
        problemas += [Problema(arquivo, *par) for par in problemas_das_convencoes(schema)]
        for campo, parte, _ in percorrer(schema):
            if isinstance(parte, dict) and "x-referencia" in parte:
                alvo = parte["x-referencia"]
                if not isinstance(alvo, str) or alvo not in por_pasta:
                    motivo = f"aponta para uma pasta sem schema: {alvo!r}"
                    problemas.append(Problema(arquivo, f"{campo}.x-referencia", motivo))

    for pasta, arquivos in por_pasta.items():
        if len(arquivos) > 1:
            motivo = f"a pasta '{pasta}' tem mais de um schema: {', '.join(arquivos)}"
            problemas += [Problema(arquivo, "$.x-pasta", motivo) for arquivo in arquivos]

    com_problema = {p.arquivo for p in problemas}
    schemas = {
        pasta: None if com_problema.intersection(arquivos) else lidos[arquivos[0]]
        for pasta, arquivos in por_pasta.items()
    }
    return schemas, problemas


# --- Itens (RN-001-03, 06, 08, 25) ---


def ler_itens(raiz: Path, pastas: set[str]) -> tuple[int, list[Item], list[Problema]]:
    data = raiz / "data"
    conferidos = 0
    itens = []
    problemas = []
    for caminho in arquivos_json(data):
        partes = caminho.relative_to(data).parts
        if partes[0] == "schemas" and len(partes) > 1:
            continue
        conferidos += 1
        arquivo = caminho.relative_to(raiz).as_posix()
        if len(partes) == 1:
            problemas.append(Problema(arquivo, "", "está fora das pastas de tipo de data/"))
            continue
        try:
            conteudo = ler_json(caminho)
        except ValueError as erro:
            problemas.append(Problema(arquivo, "", str(erro)))
            continue
        if partes[0] not in pastas:
            problemas.append(Problema(arquivo, "", f"o tipo '{partes[0]}' não tem schema"))
            continue
        if not isinstance(conteudo, dict):
            problemas.append(Problema(arquivo, "", "deve conter um único item, em um objeto"))
            continue
        itens.append(Item(arquivo, partes[0], conteudo))
        identificador = conteudo.get("id")
        if isinstance(identificador, str) and identificador != caminho.stem:
            motivo = f"'{identificador}' é diferente do nome do arquivo, '{caminho.stem}'"
            problemas.append(Problema(arquivo, "$.id", motivo))
    return conferidos, itens, problemas


def indexar(itens: list[Item]) -> tuple[dict[str, set[str]], list[Problema]]:
    """Devolve os identificadores de cada tipo e os problemas de repetição."""
    arquivos = defaultdict(list)
    for item in itens:
        if isinstance(item.conteudo.get("id"), str):
            arquivos[item.pasta, item.conteudo["id"]].append(item.arquivo)
    indice = defaultdict(set)
    problemas = []
    for (pasta, identificador), donos in arquivos.items():
        indice[pasta].add(identificador)
        for arquivo in donos if len(donos) > 1 else []:
            outros = ", ".join(outro for outro in donos if outro != arquivo)
            motivo = f"identificador repetido: '{identificador}' também está em {outros}"
            problemas.append(Problema(arquivo, "$.id", motivo))
    return indice, problemas


# --- Conteúdo e referências (RN-001-04, 05, 22) ---


def texto(valor: Any) -> str:
    return json.dumps(valor, ensure_ascii=False)


def traduzir(erro: ValidationError) -> str:
    """Motivo em português, com o valor que causou o problema."""
    valor, regra = texto(erro.instance), erro.validator_value
    match erro.validator:
        case "type":
            esperado = " ou ".join(regra) if isinstance(regra, list) else regra
            return f"{valor} não é do tipo {esperado}"
        case "enum":
            return f"{valor} não é um dos valores permitidos: {', '.join(map(texto, regra))}"
        case "const":
            return f"{valor} deveria ser {texto(regra)}"
        case "minimum":
            return f"{valor} é menor que o mínimo, {regra}"
        case "maximum":
            return f"{valor} é maior que o máximo, {regra}"
        case "pattern":
            return f"{valor} não segue o padrão {regra}"
        case "anyOf" | "oneOf" if erro.context:
            motivos = "; ".join(dict.fromkeys(traduzir(e) for e in erro.context))
            return f"{valor} não atende a nenhuma alternativa: {motivos}"
        case "x-referencia":
            return f"não existe item {valor} em data/{regra}/"
        case _:
            return f"{valor} viola a regra '{erro.validator}': {texto(regra)}"


def problemas_do_erro(arquivo: str, erro: ValidationError) -> Iterator[Problema]:
    base = erro.json_path
    if erro.validator == "required":
        for nome in erro.validator_value:
            if nome not in erro.instance:
                yield Problema(arquivo, f"{base}.{nome}", "campo obrigatório ausente")
    elif erro.validator == "additionalProperties" and erro.validator_value is False:
        declarados = erro.schema.get("properties", {})
        padroes = erro.schema.get("patternProperties", {})
        for nome in erro.instance:
            if nome not in declarados and not any(re.search(p, nome) for p in padroes):
                yield Problema(arquivo, f"{base}.{nome}", "campo não declarado no schema")
    else:
        yield Problema(arquivo, base, traduzir(erro))


def criar_validador(indice: dict[str, set[str]]) -> type:
    def referencia(_validador: Any, alvo: str, valor: Any, _schema: dict) -> Iterator[ValidationError]:
        if isinstance(valor, str) and valor not in indice.get(alvo, ()):
            yield ValidationError("referência inexistente")

    return validators.extend(Draft202012Validator, {"x-referencia": referencia})


def validar(raiz: Path) -> Resultado:
    schemas, problemas = ler_schemas(raiz)
    conferidos, itens, dos_itens = ler_itens(raiz, set(schemas))
    indice, repetidos = indexar(itens)
    problemas += dos_itens + repetidos
    validador = criar_validador(indice)
    for item in itens:
        schema = schemas[item.pasta]
        if schema is None:  # o problema já foi relatado no schema
            continue
        for erro in validador(schema, registry=Registry()).iter_errors(item.conteudo):
            problemas += problemas_do_erro(item.arquivo, erro)
    return Resultado(conferidos, sorted(set(problemas)))


def main() -> int:
    for fluxo in (sys.stdout, sys.stderr):
        fluxo.reconfigure(encoding="utf-8")
    leitor = argparse.ArgumentParser(description="Valida os dados do jogo.")
    leitor.add_argument("--raiz", type=Path, default=RAIZ, help="pasta que contém data/")
    raiz = leitor.parse_args().raiz.resolve()
    if not (raiz / "data").is_dir():
        print(f"Não foi possível verificar: {raiz / 'data'} não existe")
        return 2
    resultado = validar(raiz)
    for problema in resultado.problemas:
        print(problema)
    print(f"Arquivos conferidos: {resultado.conferidos}. Problemas: {len(resultado.problemas)}.")
    return 1 if resultado.problemas else 0


if __name__ == "__main__":
    sys.exit(main())
