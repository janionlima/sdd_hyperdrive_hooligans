"""Push real entre repositórios temporários, com um verificar.py simulado em cada commit."""

import os
import shutil
import subprocess
from pathlib import Path

import pytest

from verificar import RAIZ

SIMULADO = """
import os, sys
from pathlib import Path
dado = Path("dado.txt").read_text()
with open(os.environ["REGISTRO"], "a") as registro:
    registro.write(f"{dado} {os.environ.get('GIT_DIR')}\\n")
if dado != "valido":
    print("etapa dados: dado " + dado)
    sys.exit(1)
"""


class Clone:
    def __init__(self, base: Path):
        self.pasta, self.remoto, self.registro = base / "clone", base / "remoto", base / "registro"
        self.registro.touch()
        configuracao = base / "gitconfig"
        configuracao.write_text("[user]\nname = Teste\nemail = teste@example.invalid\n")
        locais = subprocess.run(
            ["git", "rev-parse", "--local-env-vars"], capture_output=True, text=True, check=True
        ).stdout.split()
        self.ambiente = {k: v for k, v in os.environ.items() if k not in locais} | {
            "GIT_CONFIG_GLOBAL": str(configuracao),
            "GIT_CONFIG_NOSYSTEM": "1",
            "REGISTRO": str(self.registro),
        }
        self.git("init", "-q", "--bare", str(self.remoto), pasta=base)
        self.git("init", "-q", "-b", "main", str(self.pasta), pasta=base)
        self.git("remote", "add", "origin", str(self.remoto))
        for arquivo in (".githooks/pre-push", "tools/pre_push.py"):
            (self.pasta / arquivo).parent.mkdir(exist_ok=True)
            shutil.copy(RAIZ / arquivo, self.pasta / arquivo)
        (self.pasta / "tools/verificar.py").write_text(SIMULADO, encoding="utf-8")

    def git(self, *argumentos, pasta=None, ok=True, **ambiente):
        processo = subprocess.run(
            ["git", *argumentos],
            cwd=pasta or self.pasta,
            env=self.ambiente | ambiente,
            capture_output=True,
            stdin=subprocess.DEVNULL,
        )
        saida = (processo.stdout + processo.stderr).decode("utf-8", "replace")
        assert (processo.returncode == 0) is ok, saida
        return saida.strip()

    def commitar(self, dado):
        (self.pasta / "dado.txt").write_text(dado)
        self.git("add", "-A")
        self.git("commit", "-q", "--allow-empty", "-m", dado)
        return self.git("rev-parse", "HEAD")

    def refs(self):
        linhas = self.git("ls-remote", str(self.remoto)).splitlines()
        return {ref: sha for sha, ref in (linha.split("\t") for linha in linhas) if ref != "HEAD"}

    def verificados(self):
        return [linha.split()[0] for linha in self.registro.read_text().splitlines()]


@pytest.fixture
def clone(tmp_path):
    clone = Clone(tmp_path)
    # O comando documentado em contracts/cli.md.
    clone.git("config", "core.hooksPath", ".githooks")
    return clone


def test_rn_001_20_push_valido_chega_ao_remoto(clone):
    sha = clone.commitar("valido")
    clone.git("push", "origin", "main:verificar")
    assert clone.refs() == {"refs/heads/verificar": sha}
    assert clone.verificados() == ["valido"]


def test_rn_001_20_push_invalido_e_impedido_com_o_motivo(clone):
    clone.commitar("quebrado")
    assert "etapa dados: dado quebrado" in clone.git("push", "origin", "main", ok=False)
    assert clone.refs() == {}


def test_rn_001_20_correcao_sem_commit_nao_influencia_nem_e_alterada(clone):
    clone.commitar("quebrado")
    (clone.pasta / "dado.txt").write_text("valido")
    antes = clone.git("status", "--porcelain")
    clone.git("push", "origin", "main", ok=False)
    assert (clone.pasta / "dado.txt").read_text() == "valido"
    assert clone.git("status", "--porcelain") == antes


def test_rn_001_20_apagar_branch_ou_tag_nao_verifica(clone):
    clone.commitar("valido")
    clone.git("tag", "v1")
    clone.git("push", "--no-verify", "origin", "main:x", "v1")
    clone.git("push", "origin", "--delete", "x", "v1")
    assert clone.refs() == {}
    assert clone.verificados() == []


@pytest.mark.parametrize("tag", [("v1",), ("-a", "v1", "-m", "anotada")], ids=["leve", "anotada"])
def test_rn_001_20_tag_com_commit_invalido_e_impedida(clone, tag):
    clone.commitar("quebrado")
    clone.git("tag", *tag)
    clone.git("push", "origin", "v1", ok=False)
    assert clone.refs() == {}
    assert clone.verificados() == ["quebrado"]


def test_rn_001_20_varios_branches_verificam_cada_commit_distinto(clone):
    clone.commitar("valido")
    clone.git("branch", "igual")
    clone.git("switch", "-q", "-c", "outro")
    clone.commitar("quebrado")
    clone.git("push", "origin", "main", "igual", "outro", ok=False)
    assert sorted(clone.verificados()) == ["quebrado", "valido"]
    assert clone.refs() == {}


def test_rn_001_20_git_dir_nao_chega_ao_verificador(clone):
    clone.commitar("valido")
    clone.git("push", "origin", "main", GIT_DIR=str(clone.pasta / ".git"))
    assert clone.registro.read_text().split() == ["valido", "None"]


def test_rn_001_20_commit_sem_as_ferramentas_e_impedido(clone):
    verificador = clone.pasta / "tools/verificar.py"
    verificador.unlink()
    clone.commitar("valido")
    assert "tools/verificar.py" in clone.git("push", "origin", "main", ok=False)
    assert clone.refs() == {}


def test_rn_001_20_sem_uv_o_push_e_impedido_com_o_motivo(clone):
    clone.commitar("valido")
    pastas = os.environ["PATH"].split(os.pathsep)
    sem_uv = [p for p in pastas if not shutil.which("uv", path=p)]
    assert shutil.which("git", path=os.pathsep.join(sem_uv))
    saida = clone.git("push", "origin", "main", ok=False, PATH=os.pathsep.join(sem_uv))
    assert "uv" in saida and "docs.astral.sh" in saida
    assert clone.refs() == {}


def test_rn_001_21_uma_ativacao_vale_para_todos_os_pushes(clone):
    for i in range(2):
        clone.commitar("valido")
        clone.git("push", "origin", f"main:b{i}")
    assert clone.verificados() == ["valido", "valido"]


def test_rn_001_24_hook_tem_fim_de_linha_do_linux():
    assert b"\r" not in (RAIZ / ".githooks/pre-push").read_bytes()
