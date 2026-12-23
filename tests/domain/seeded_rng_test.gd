extends GdUnitTestSuite

const SEED := 12345
# Obtidos direto do RandomNumberGenerator do Godot 4.7.2, com next_int(0, 999999).
# Mudar estes valores muda as runs de todas as seeds: só faça isso de propósito (RN-001-23).
const REFERENCE: Array[int] = [
	476956, 539747, 728241, 338820, 463406, 873269, 236141, 420088, 282938, 148953,
]


func _draw(rng: SeededRng, count: int) -> Array[int]:
	var values: Array[int] = []
	for i in count:
		values.append(rng.next_int(0, 999999))
	return values


func test_rn_001_14_mesma_seed_mesma_sequencia() -> void:
	assert_array(_draw(SeededRng.new(SEED), 100)).is_equal(_draw(SeededRng.new(SEED), 100))


func test_rn_001_14_seeds_diferentes_sequencias_diferentes() -> void:
	assert_array(_draw(SeededRng.new(SEED), 100)).is_not_equal(_draw(SeededRng.new(54321), 100))


func test_rn_001_14_intervalo_inclui_os_extremos() -> void:
	var rng := SeededRng.new(SEED)
	var seen := {}
	for i in 200:
		seen[rng.next_int(-1, 1)] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([-1, 0, 1])


func test_rn_001_15_sorteios_externos_nao_interferem() -> void:
	var expected := _draw(SeededRng.new(SEED), 100)
	var rng := SeededRng.new(SEED)
	var other := SeededRng.new(54321)
	var values: Array[int] = []
	for i in 100:
		randi()
		other.next_int(0, 10)
		seed(i)
		values.append(rng.next_int(0, 999999))
	randomize()
	assert_array(values).is_equal(expected)


func test_rn_001_23_sequencia_igual_a_de_referencia() -> void:
	assert_array(_draw(SeededRng.new(SEED), REFERENCE.size())).is_equal(REFERENCE)
