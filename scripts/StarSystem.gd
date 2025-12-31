extends RefCounted
class_name StarSystem
## Representa um sistema estelar com um sol
## Pode ter subsistemas filhos para criar uma estrutura hierárquica

var id: int
var position: Vector2  # Posição do sol no espaço
var star_color: Color
var resources: Dictionary = {}  # Recursos disponíveis no sistema (fuel, oxygen, materials)
var initial_resources: Dictionary = {}  # Recursos iniciais (para calcular decréscimo)
var exploration_count: int = 0  # Quantas vezes foi explorado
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
	# Guarda recursos iniciais
	initial_resources = {
		"fuel": fuel,
		"oxygen": oxygen,
		"materials": materials.duplicate(true)  # Deep copy
	}

func on_explored():
	"""Chamado quando o sistema é explorado - incrementa contador"""
	exploration_count += 1
	_update_resources_after_exploration()

func _update_resources_after_exploration():
	"""Atualiza recursos após exploração (reduz progressivamente)"""
	# Redução: 100% primeira vez, 50% segunda, 30% terceira, 15% quarta, 5% quinta+
	# Depois de 5 explorações, recursos ficam muito baixos mas não zeram
	var reduction_rates = [1.0, 0.5, 0.3, 0.15, 0.05]
	var reduction = reduction_rates[min(exploration_count, reduction_rates.size() - 1)]
	
	# Atualiza fuel e oxygen
	if initial_resources.has("fuel"):
		resources.fuel = initial_resources.fuel * reduction
	if initial_resources.has("oxygen"):
		resources.oxygen = initial_resources.oxygen * reduction
	
	# Atualiza materiais
	if initial_resources.has("materials") and resources.has("materials"):
		for mat_type in initial_resources.materials:
			if mat_type in resources.materials:
				resources.materials[mat_type] = initial_resources.materials[mat_type] * reduction
