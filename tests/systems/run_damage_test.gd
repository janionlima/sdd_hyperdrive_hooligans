extends GdUnitTestSuite

const SHIP := {
	"id": "teste", "velocidade": 400.0, "tamanho": {"largura": 100.0, "altura": 60.0},
	"casco_max": 40.0, "invulnerabilidade_s": 1.0, "hitbox_raio": 5.0,
}
const WEAPON := {
	"id": "arma", "projetil": "tiro", "espacamento": 0.0,
	"niveis": [{"dano": 1.0, "cadencia_s": 0.25, "projeteis": 1.0}],
}
const PROJECTILE := {"id": "tiro", "velocidade": 900.0, "raio": 6.0}

var run: Run
var direction := Vector2i.ZERO
var events: Array[String] = []


func before_test() -> void:
	direction = Vector2i.ZERO
	events = []
	Events.ship_invulnerability_started.connect(_on_started)
	Events.ship_invulnerability_ended.connect(_on_ended)
	Events.ship_destroyed.connect(_on_destroyed)
	run = auto_free(Run.new(SHIP, WEAPON, PROJECTILE, func() -> Vector2i: return direction))
	add_child(run)
	run.set_physics_process(false)


func after_test() -> void:
	Events.ship_invulnerability_started.disconnect(_on_started)
	Events.ship_invulnerability_ended.disconnect(_on_ended)
	Events.ship_destroyed.disconnect(_on_destroyed)


func _on_started() -> void:
	events.append("início")


func _on_ended() -> void:
	events.append("fim")


func _on_destroyed() -> void:
	events.append("destruída")


func advance(seconds: float) -> void:
	for i in roundi(seconds * 60):
		run.advance(1.0 / 60.0)


func test_rn_002_06_casco_vem_do_dado() -> void:
	assert_float(run.ship.hull.current).is_equal(40.0)


func test_rn_002_10_anuncia_inicio_e_fim_da_invulnerabilidade() -> void:
	run.ship.take_damage(10.0)
	assert_array(events).is_equal(["início"])
	advance(0.9)
	run.ship.take_damage(10.0)
	assert_array(events).is_equal(["início"])
	advance(0.1)
	assert_array(events).is_equal(["início", "fim"])
	advance(1.0)
	assert_array(events).is_equal(["início", "fim"])


func test_rn_002_13_destruicao_anunciada_uma_vez() -> void:
	run.ship.take_damage(30.0)
	assert_array(events).not_contains(["destruída"])
	advance(1.0)
	run.ship.take_damage(10.0)
	run.ship.take_damage(10.0)
	advance(2.0)
	run.ship.take_damage(10.0)
	assert_array(events).is_equal(["início", "fim", "destruída"])


func test_rn_002_14_nave_destruida_sai_de_acao() -> void:
	advance(0.3)
	var shots := run.projectiles.active_count()
	assert_int(shots).is_equal(2)
	var shot := run.projectiles.position_of(0)
	var position := run.ship.position
	run.ship.take_damage(40.0)
	direction = Vector2i.UP
	advance(0.5)
	assert_that(run.ship.position).is_equal(position)
	assert_int(run.projectiles.active_count()).is_equal(shots)
	assert_vector(run.projectiles.position_of(0)).is_equal_approx(shot + Vector2(450, 0), Vector2(0.05, 0.0))
	advance(2.0)
	assert_int(run.projectiles.active_count()).is_equal(0)
