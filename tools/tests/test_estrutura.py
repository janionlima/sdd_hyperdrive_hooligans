import pytest

from verificar import RAIZ

PASTAS = """
src/domain src/systems src/behaviors src/presentation src/platform
data/schemas data/enemies data/weapons data/upgrades data/stages data/collectibles data/achievements
tests/domain tests/systems tests/simulation
""".split()


@pytest.mark.parametrize("pasta", PASTAS)
def test_rn_001_02_pasta_existe_em_um_clone_novo(pasta):
    caminho = RAIZ / pasta
    assert caminho.is_dir()
    # O Git não guarda pasta vazia: sem conteúdo, ela precisa do .gitkeep.
    assert any(caminho.iterdir()), f"{pasta} está vazia e sumiria em um clone"
