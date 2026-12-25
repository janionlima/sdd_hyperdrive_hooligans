"""Roda as verificações do projeto: as mesmas à mão, no hook de pre-push e na integração contínua.

Contrato: specs/001-projeto-base-ci/contracts/cli.md
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
from collections.abc import Callable
from pathlib import Path
from typing import NamedTuple

RAIZ = Path(__file__).resolve().parent.parent
VERSAO_GODOT = "4.7.2"
LIMITE_SEGUNDOS = 300


class NaoVerificavel(Exception):
    """A etapa não pôde rodar; é diferente de ter rodado e falhado."""


class Etapa(NamedTuple):
    executar: Callable[[Path], bool]
    usa_godot: bool = True


def localizar_godot() -> str:
    """Devolve o executável do Godot, só se for da versão exigida."""
    exigida = f"é preciso o Godot {VERSAO_GODOT}-stable, em GODOT_BIN ou no PATH"
    godot = os.environ.get("GODOT_BIN") or shutil.which("godot")
    if not godot:
        raise NaoVerificavel(f"Godot não encontrado: {exigida}")
    try:
        resposta = subprocess.run(
            [godot, "--version"], capture_output=True, stdin=subprocess.DEVNULL, timeout=60
        )
    except (OSError, subprocess.TimeoutExpired) as erro:
        raise NaoVerificavel(f"Godot não pôde ser executado ({erro}): {exigida}") from erro
    versao = resposta.stdout.decode("utf-8", "replace").strip()
    if not versao.startswith(f"{VERSAO_GODOT}.stable"):
        raise NaoVerificavel(f"versão errada ({versao or 'desconhecida'}): {exigida}")
    return godot


def rodar_python(argumentos: list[str], raiz: Path) -> int:
    ambiente = os.environ | {"PYTHONUTF8": "1"}
    return subprocess.run([sys.executable, *argumentos], cwd=raiz, env=ambiente).returncode


def etapa_ferramentas(raiz: Path) -> bool:
    """Testes das ferramentas, sem os que consultam o GitHub."""
    return rodar_python(["-m", "pytest", "-q", "tools/tests", "-m", "not remoto"], raiz) == 0


def etapa_dados(raiz: Path) -> bool:
    """Validação de data/ (RN-001-03 a 10, 22, 25)."""
    validador = Path(__file__).resolve().with_name("validar_dados.py")
    codigo = rodar_python([str(validador), "--raiz", str(raiz)], raiz)
    if codigo == 2:
        raise NaoVerificavel("a validação dos dados não pôde rodar")
    return codigo == 0


def rodar_godot(raiz: Path, *argumentos: str, sem_tela: bool = True) -> tuple[int, str]:
    """Roda o Godot e devolve o código de saída e o log."""
    tela = ["--headless"] if sem_tela else []
    comando = [localizar_godot(), *tela, "--path", str(raiz), *argumentos]
    try:
        processo = subprocess.run(
            comando,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            stdin=subprocess.DEVNULL,
            timeout=LIMITE_SEGUNDOS,
        )
    except subprocess.TimeoutExpired as erro:
        log = (erro.stdout or b"").decode("utf-8", "replace")
        return 1, f"{log}\nO Godot não terminou em {LIMITE_SEGUNDOS} s."
    return processo.returncode, processo.stdout.decode("utf-8", "replace")


def erros_no_log(log: str) -> list[str]:
    """O Godot termina com 0 mesmo com erro de script; o log é que os mostra."""
    return [linha for linha in log.splitlines() if linha.startswith(("ERROR", "SCRIPT ERROR"))]


def importar(raiz: Path) -> bool:
    """Gera a pasta .godot, que um clone novo não tem."""
    codigo, log = rodar_godot(raiz, "--import")
    if codigo != 0:
        print(log)
        print(f"A importação do projeto terminou com código {codigo}.")
    return codigo == 0


def etapa_testes(raiz: Path) -> bool:
    """Testes do jogo no gdUnit4, sem editor nem tela (RN-001-11 a 13).

    Sem testes, o gdUnit4 termina com 0 e não gera relatório; por isso os testes são contados.
    """
    relatorios = raiz / "reports"
    shutil.rmtree(relatorios, ignore_errors=True)
    relatorios.mkdir()
    (relatorios / ".gdignore").touch()  # o Godot não deve importar os relatórios
    if not importar(raiz):
        return False
    codigo, log = rodar_godot(
        raiz, "-s", "res://addons/gdUnit4/bin/GdUnitCmdTool.gd", "-a", "res://tests",
        "--ignoreHeadlessMode",
    )  # fmt: skip
    print(log)
    rodados = 0
    for relatorio in relatorios.rglob("results.xml"):
        total = ET.parse(relatorio).getroot()
        rodados += int(total.get("tests", 0)) - int(total.get("skipped", 0))
    print(f"Testes rodados: {rodados}. Código do gdUnit4: {codigo}.")
    return codigo == 0 and rodados > 0


def etapa_cena(raiz: Path) -> bool:
    """Roda a cena inicial por alguns quadros e confere o log (RN-001-01)."""
    projeto = (raiz / "project.godot").read_text(encoding="utf-8")
    if not re.search(r'^run/main_scene="[^"]', projeto, re.MULTILINE):
        # Rodar assim abriria uma janela de erro do Godot no Windows, mesmo com --headless.
        print("O projeto não tem cena principal (run/main_scene em project.godot).")
        return False
    if not importar(raiz):
        return False
    codigo, log = rodar_godot(raiz, "--quit-after", "30")
    print(log)
    erros = erros_no_log(log)
    if codigo != 0 or erros:
        print(f"A cena inicial terminou com código {codigo} e {len(erros)} erro(s) no log.")
    return codigo == 0 and not erros


def etapa_carga(raiz: Path) -> bool:
    """Teste de carga contra regressões grandes; não comprova a meta (RN-002-24)."""
    medidor = Path(__file__).resolve().with_name("carga.py")
    codigo = rodar_python([str(medidor), "--fps", "60", "--sem-tela"], raiz)
    if codigo == 2:
        raise NaoVerificavel("o teste de carga não pôde rodar")
    return codigo == 0


ETAPAS: dict[str, Etapa] = {
    "ferramentas": Etapa(etapa_ferramentas),
    "dados": Etapa(etapa_dados, usa_godot=False),
    "testes": Etapa(etapa_testes),
    "cena": Etapa(etapa_cena),
    "carga": Etapa(etapa_carga),
}


def main(argumentos: list[str] | None = None, etapas: dict[str, Etapa] = ETAPAS) -> int:
    for fluxo in (sys.stdout, sys.stderr):
        fluxo.reconfigure(encoding="utf-8")
    leitor = argparse.ArgumentParser(description="Roda a verificação do projeto.")
    leitor.add_argument("etapa", nargs="?", choices=list(etapas), help="padrão: todas")
    escolhida = leitor.parse_args(argumentos).etapa

    codigo = 0
    resumo = []
    for nome in [escolhida] if escolhida else etapas:
        print(f"== {nome} ==", flush=True)
        passou = False
        try:
            if etapas[nome].usa_godot:
                localizar_godot()
            passou = etapas[nome].executar(RAIZ)
            if not passou:
                codigo = max(codigo, 1)
        except NaoVerificavel as motivo:
            print(f"Não foi possível verificar: {motivo}")
            codigo = 2
        except Exception as erro:
            print(f"Erro inesperado: {type(erro).__name__}: {erro}")
            codigo = max(codigo, 1)
        resumo.append(f"{nome}: {'OK' if passou else 'FALHOU'}")

    print("\n== resumo ==")
    print("\n".join(resumo), flush=True)
    return codigo


if __name__ == "__main__":
    sys.exit(main())
