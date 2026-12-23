# Modelo de dados: Nave do jogador e pool de projéteis

## Dados (arquivos)

Convenções em [contracts/schemas.md da spec 001](../001-projeto-base-ci/contracts/schemas.md). Todo campo é
obrigatório. Todo `id` segue o padrão `^[a-z][a-z0-9_]*$`.

### Nave — `data/schemas/ship.json`, pasta `ships`

| Campo | Tipo | Restrição | Regra |
| --- | --- | --- | --- |
| `id`, `nome` | texto | `nome` não vazio | RN-002-25 |
| `velocidade` | número | > 0, em unidades por segundo | RN-002-02 |
| `casco_max` | número | > 0 | RN-002-06 |
| `invulnerabilidade_s` | número | > 0, em segundos | RN-002-09 |
| `tamanho` | objeto `{ largura, altura }` | números > 0 | RN-002-04 |
| `hitbox_raio` | número | > 0 | RN-002-11 |
| `arma_inicial` | referência | `weapons` | RN-002-15 |

O schema não compara campos. Que a hitbox cabe no desenho (`2 × hitbox_raio` menor que `largura` e que
`altura`) é conferido por um teste sobre todas as naves de `data/ships/`.

### Arma — `data/schemas/weapon.json`, pasta `weapons`

| Campo | Tipo | Restrição | Regra |
| --- | --- | --- | --- |
| `id` | texto | | RN-002-25 |
| `projetil` | referência | `projectiles` | RN-002-25 |
| `espacamento` | número | ≥ 0 | RN-002-18 |
| `niveis` | lista | ao menos 1 item | RN-002-17 |
| `niveis[].dano` | número | > 0 | RN-002-17 |
| `niveis[].cadencia_s` | número | > 0, em segundos entre disparos | RN-002-16 |
| `niveis[].projeteis` | inteiro | ≥ 1 | RN-002-17 |

### Tipo de projétil — `data/schemas/projectile.json`, pasta `projectiles`

| Campo | Tipo | Restrição | Regra |
| --- | --- | --- | --- |
| `id` | texto | | RN-002-25 |
| `velocidade` | número | > 0, em unidades por segundo | RN-002-19 |
| `raio` | número | > 0 | RN-002-21 |

### Itens criados

`ships/nave_inicial.json` → `weapons/laser_pulsante.json` → `projectiles/pulso_laser.json`

Casco, invulnerabilidade e nível 1 do `laser_pulsante` partem dos valores do GDD. Velocidades, tamanhos e
espaçamento, que o GDD não define, recebem um valor inicial a ajustar jogando.

## Estado em jogo

| Estado | Conteúdo | Invariantes |
| --- | --- | --- |
| Casco (`Hull`) | valor atual, máximo, invulnerabilidade restante | 0 ≤ atual ≤ máximo |
| Nave (`Ship`) | posição, casco, dado da nave | desenho inteiro na área de jogo |
| Temporizador (`FireTimer`) | tempo até o próximo disparo | não depende do tamanho do passo |
| Pool (`ProjectileSystem`) | listas de posição, velocidade, raio, dano e tipo; quantidade ativa; capacidade | ativa ≤ capacidade; capacidade nunca diminui |

### Transições do casco

```text
VULNERÁVEL ──dano > 0, casco restante > 0──▶ INVULNERÁVEL ──tempo completo──▶ VULNERÁVEL
VULNERÁVEL ──dano > 0, casco chega a 0────▶ DESTRUÍDA (final; anunciada uma vez)
```

Dano menor ou igual a zero não causa transição. Em INVULNERÁVEL e DESTRUÍDA, todo dano é ignorado.

### Transições do projétil

```text
LIVRE ──disparo (todos os campos são sobrescritos)──▶ ATIVO ──inteiramente fora da área──▶ LIVRE
```

Sem livre, a capacidade dobra, e o disparo segue.
