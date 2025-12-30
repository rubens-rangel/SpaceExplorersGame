extends RefCounted
class_name StarSystem
## Representa um sistema estelar com um sol
## Pode ter subsistemas filhos para criar uma estrutura hierárquica

var id: int
var position: Vector2  # Posição do sol no espaço
var star_color: Color
var resources: Dictionary = {}  # Recursos disponíveis no sistema (fuel, oxygen, materials)
var risk_level: int = 1
var subsystems: Array[StarSystem] = []  # Subsistemas filhos

func _init(system_id: int, system_position: Vector2):
	id = system_id
	position = system_position
	# Gera cor aleatória para a estrela
	var colors = [
		Color(1.0, 0.95, 0.8),   # Amarelo (Sol)
		Color(1.0, 0.7, 0.4),    # Laranja
		Color(1.0, 0.4, 0.2),    # Vermelho
		Color(0.9, 0.9, 1.0),    # Branco
		Color(0.7, 0.8, 1.0)     # Azul
	]
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	star_color = colors[rng.randi() % colors.size()]

func add_subsystem(subsystem: StarSystem):
	"""Adiciona um subsistema filho"""
	subsystems.append(subsystem)

func set_resources(fuel: float, oxygen: float, materials: Dictionary):
	"""Define os recursos do sistema"""
	resources = {
		"fuel": fuel,
		"oxygen": oxygen,
		"materials": materials
	}
