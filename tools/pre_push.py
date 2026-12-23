"""Hook de pre-push: verifica o conteúdo dos commits enviados, não o da pasta de trabalho (RN-001-20).

Cada commit é exportado para uma pasta temporária, onde roda o verificar.py do próprio commit.
"""

import io
import os
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path


def git(*argumentos: str) -> bytes:
    return subprocess.run(["git", *argumentos], capture_output=True, check=True).stdout


def commits_enviados(linhas: list[str]) -> list[str]:
    """Lê o formato do Git: ref local, objeto local, ref remota, objeto remoto."""
    commits = []
    for linha in linhas:
        objeto = linha.split()[1]
        if set(objeto) == {"0"}:  # apaga uma ref: não envia conteúdo
            continue
        commits.append(git("rev-parse", "--verify", f"{objeto}^{{commit}}").decode().strip())
    return list(dict.fromkeys(commits))


def ambiente_limpo() -> dict[str, str]:
    """Sem o que aponta para este repositório, para que os testes não ajam sobre ele."""
    proibidas = {*git("rev-parse", "--local-env-vars").decode().split(), "VIRTUAL_ENV"}
    return {nome: valor for nome, valor in os.environ.items() if nome not in proibidas}


def verificar(commit: str) -> bool:
    print(f"Verificando o commit {commit[:10]}...", flush=True)
    conteudo = git("archive", "--format=tar", commit)
    with tempfile.TemporaryDirectory(prefix="pre-push-", ignore_cleanup_errors=True) as pasta:
        with tarfile.open(fileobj=io.BytesIO(conteudo)) as pacote:
            pacote.extractall(pasta, filter="data")
        if not (Path(pasta) / "tools" / "verificar.py").is_file():
            print("O commit não tem tools/verificar.py, então não pode ser verificado.")
            return False
        comando = ["uv", "run", "python", "tools/verificar.py"]
        processo = subprocess.run(
            comando, cwd=pasta, env=ambiente_limpo(), stdin=subprocess.DEVNULL
        )
        return processo.returncode == 0


def main() -> int:
    for fluxo in (sys.stdout, sys.stderr):
        fluxo.reconfigure(encoding="utf-8")
    try:
        reprovados = [c for c in commits_enviados(sys.stdin.readlines()) if not verificar(c)]
    except subprocess.CalledProcessError as erro:
        print(erro.stderr.decode("utf-8", "replace"))
        print("Push impedido: não foi possível ler o que está sendo enviado.")
        return 1
    if reprovados:
        print(f"\nPush impedido: a verificação falhou em {', '.join(c[:10] for c in reprovados)}.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
