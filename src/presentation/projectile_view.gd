class_name ProjectileView
extends MultiMeshInstance2D
## Desenha todos os projéteis de um [ProjectileSystem] de uma vez (RN-002-29, RN-002-30).

const SEGMENTS := 24
## Números por instância em um MultiMesh 2D: duas linhas de (x, y, vazio, origem).
const STRIDE := 8

var _system: ProjectileSystem
var _buffer := PackedFloat32Array()


func _init(system: ProjectileSystem) -> void:
	_system = system
	modulate = Palette.PLAYER_SHOT
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.mesh = _circle()
	multimesh.visible_instance_count = 0
	# Sem isto, o Godot recalcularia os limites de todas as instâncias a cada passo.
	var area := Run.play_area()
	multimesh.custom_aabb = AABB(
		Vector3(area.position.x, area.position.y, 0), Vector3(area.size.x, area.size.y, 0)
	)
	_system.updated.connect(_refresh)


func _refresh() -> void:
	var count := _system.active_count()
	if _system.capacity() != multimesh.instance_count:
		multimesh.instance_count = _system.capacity()
		_buffer.resize(multimesh.instance_count * STRIDE)
	for i in count:
		var at := i * STRIDE
		var radius := _system.radius_of(i)
		var center := _system.position_of(i)
		_buffer[at] = radius
		_buffer[at + 3] = center.x
		_buffer[at + 5] = radius
		_buffer[at + 7] = center.y
	if count > 0:
		multimesh.buffer = _buffer
	multimesh.visible_instance_count = count


## Círculo de raio 1: a escala de cada instância é o raio do projétil.
static func _circle() -> ArrayMesh:
	var vertices := PackedVector2Array([Vector2.ZERO])
	var indices := PackedInt32Array()
	for i in SEGMENTS:
		vertices.append(Vector2.from_angle(TAU * i / SEGMENTS))
		indices.append_array([0, i + 1, (i + 1) % SEGMENTS + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
