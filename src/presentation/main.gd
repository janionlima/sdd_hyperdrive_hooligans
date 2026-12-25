class_name Main
extends Node2D
## Carrega os dados e monta a partida ou, se houver problemas, a tela que os explica (RN-002-26).

const SHIP_ID := "nave_inicial"
const FOLDERS: Array[String] = ["ships", "weapons", "projectiles"]

## Pasta que contém [code]data/[/code].
@export var data_root := "res://"

var run: Run
var background: Background
var ship_view: ShipView
var debug_hull_label: DebugHullLabel
var error_screen: DataErrorScreen

# Guardada aqui porque um Callable não mantém vivo o objeto a que pertence.
var _input_reader: PlayerInput


func _ready() -> void:
	var catalog := DataFiles.load_catalog(data_root, FOLDERS)
	var ship_data := catalog.find("ships", SHIP_ID)
	var problems := catalog.problems
	if problems.is_empty() and ship_data.is_empty():
		problems.append(DataProblem.new("data/ships/%s.json" % SHIP_ID, "", "a nave '%s' não existe" % SHIP_ID))
	if problems.is_empty():
		var weapon_data := catalog.find("weapons", ship_data["arma_inicial"])
		_start(ship_data, weapon_data, catalog.find("projectiles", weapon_data["projetil"]))
	else:
		_refuse(problems)


func _start(ship_data: Dictionary, weapon_data: Dictionary, projectile_data: Dictionary) -> void:
	background = Background.new()
	add_child(background)
	_input_reader = PlayerInput.new()
	run = Run.new(ship_data, weapon_data, projectile_data, _input_reader.direction)
	ship_view = ShipView.new(run.ship.size, run.ship.hitbox_radius)
	run.ship.add_child(ship_view)
	add_child(ProjectileView.new(run.projectiles))
	add_child(run)
	var debug_damage := DebugDamage.new(run.ship)
	add_child(debug_damage)
	debug_hull_label = DebugHullLabel.new(debug_damage)
	add_child(debug_hull_label)


func _refuse(problems: Array[DataProblem]) -> void:
	for problem in problems:
		push_error(str(problem))
	error_screen = DataErrorScreen.new(problems)
	add_child(error_screen)
