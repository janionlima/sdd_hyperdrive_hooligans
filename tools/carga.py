"""Roda o teste de carga com 1.000 projéteis ativos e avalia o relatório (RN-002-24).

Contrato: specs/002-nave-pool-projeteis/contracts/carga.md
"""

import argparse
import json
import sys

import verificar

CENA = "res://tests/load/projectile_load.tscn"
MARCA = "CARGA "
ATIVOS = 1000
PERCENTUAL = 99
CAMPOS = {"tempos_us", "ativos_min", "capacidade_inicio", "capacidade_fim", "processador", "video"}


def ler_relatorio(log: str) -> dict | None:
    """Devolve o relatório final do log ou None, se ele falta ou está incompleto."""
    for linha in log.splitlines():
        if linha.startswith(MARCA):
            try:
                relatorio = json.loads(linha.removeprefix(MARCA))
            except json.JSONDecodeError:
                return None
            return relatorio if CAMPOS <= relatorio.keys() else None
    return None


def avaliar(relatorio: dict, fps: int) -> list[str]:
    """Imprime as medidas e devolve os motivos de reprovação."""
    problemas = []
    if relatorio["ativos_min"] < ATIVOS:
        problemas.append(f"houve quadro com {relatorio['ativos_min']} projéteis ativos, e não {ATIVOS}")
    inicio, fim = relatorio["capacidade_inicio"], relatorio["capacidade_fim"]
    if inicio != fim:
        problemas.append(f"a capacidade do pool mudou de {inicio} para {fim}")

    tempos = sorted(relatorio["tempos_us"])
    total = len(tempos)
    if not total:
        return [*problemas, "nenhum quadro foi medido"]
    no_limite = sum(tempo * fps <= 1_000_000 for tempo in tempos)
    p99 = tempos[(total * 99 + 99) // 100 - 1]
    print(f"Processador: {relatorio['processador']}")
    print(f"Placa de vídeo: {relatorio['video'] or 'nenhuma (sem tela)'}")
    print(f"Quadros medidos: {total}, em {sum(tempos) / 1e6:.1f} s")
    print(
        f"Tempo por quadro: mediana {tempos[total // 2] / 1000:.2f} ms, "
        f"p99 {p99 / 1000:.2f} ms, pior {tempos[-1] / 1000:.2f} ms"
    )
    print(f"No limite de {1000 / fps:.2f} ms: {100 * no_limite / total:.2f}% dos quadros")
    if no_limite * 100 < total * PERCENTUAL:
        problemas.append(f"menos de {PERCENTUAL}% dos quadros no limite")
    return problemas


def medir(fps: int, sem_tela: bool) -> bool:
    if not verificar.importar(verificar.RAIZ):
        return False
    codigo, log = verificar.rodar_godot(
        verificar.RAIZ, "--fixed-fps", "60", "--disable-vsync", CENA,
        "--", "--quadros=3600" if sem_tela else "--segundos=60",
        sem_tela=sem_tela,
    )  # fmt: skip
    problemas = [f"erro no log: {erro}" for erro in verificar.erros_no_log(log)]
    if codigo != 0:
        problemas.append(f"o Godot terminou com código {codigo}")
    relatorio = ler_relatorio(log)
    if relatorio is None:
        print("\n".join(linha for linha in log.splitlines() if not linha.startswith(MARCA)))
        problemas.append("o relatório final falta ou está incompleto")
    else:
        problemas += avaliar(relatorio, fps)
    print("\n".join(f"FALHOU: {problema}" for problema in problemas) or "Passou.")
    return not problemas


def fps_valido(texto: str) -> int:
    fps = int(texto)
    if fps <= 0:
        raise ValueError
    return fps


def main(argumentos: list[str] | None = None) -> int:
    for fluxo in (sys.stdout, sys.stderr):
        fluxo.reconfigure(encoding="utf-8")
    leitor = argparse.ArgumentParser(description="Mede o jogo com 1.000 projéteis ativos.")
    leitor.add_argument("--fps", type=fps_valido, default=120, help="limite por quadro: 1/FPS s (padrão: 120)")
    leitor.add_argument("--sem-tela", action="store_true", help="3.600 quadros, sem abrir janela")
    opcoes = leitor.parse_args(argumentos)
    try:
        verificar.localizar_godot()
        return 0 if medir(opcoes.fps, opcoes.sem_tela) else 1
    except verificar.NaoVerificavel as motivo:
        print(f"Não foi possível medir: {motivo}")
        return 2


if __name__ == "__main__":
    sys.exit(main())
