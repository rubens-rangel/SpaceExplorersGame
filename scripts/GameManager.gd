extends Node
## Gerenciador principal do jogo
## Controla o estado global, recursos e transições entre cenas

signal resources_changed
signal crew_changed
signal ship_integrity_changed
signal game_over

# Preloads para garantir que as classes sejam reconhecidas
const TechnologyTreeClass = preload("res://scripts/TechnologyTree.gd")
const DiscoverySystemClass = preload("res://scripts/DiscoverySystem.gd")
const EventSystemClass = preload("res://scripts/EventSystem.gd")
const ShipClass = preload("res://scripts/Ship.gd")

var ship
var current_sector: int = 0
var visited_sectors: Array[int] = []
var planets_discovered: Array = []

# Novos sistemas
var technology_tree
var discovery_system
var event_system

func _ready():
	# Inicializa sistemas
	technology_tree = TechnologyTreeClass.new()
	discovery_system = DiscoverySystemClass.new()
	event_system = EventSystemClass.new()
	
	# Inicializa a nave com valores padrão
	ship = ShipClass.new()
	
	ship.initialize_default()
	
	# Conecta sinais para propagação
	ship.resources_changed.connect(_on_resources_changed)
	ship.crew_changed.connect(_on_crew_changed)
	ship.integrity_changed.connect(_on_integrity_changed)
	ship.game_over.connect(_on_game_over)

func _process(delta):
	"""Atualiza sistemas que precisam de delta time"""
	# Atualiza pesquisa de tecnologia
	if technology_tree.current_research != "":
		var lab_level = 1
		if ShipInterior.ShipRoom.LAB in ship.rooms:
			lab_level = ship.rooms[ShipInterior.ShipRoom.LAB].level
		technology_tree.update_research(delta, lab_level)
	
	# Atualiza sistema de descobertas
	discovery_system.update_time(delta)

func _on_resources_changed():
	resources_changed.emit()

func _on_crew_changed():
	crew_changed.emit()

func _on_integrity_changed():
	ship_integrity_changed.emit()

func _on_game_over():
	game_over.emit()

func travel_to_sector(sector: int):
	"""Navega para um novo setor"""
	current_sector = sector
	if not sector in visited_sectors:
		visited_sectors.append(sector)
		discovery_system.record_sector_traveled()
	
	# Consome combustível baseado na distância (aumenta com setor)
	var base_cost = 10.0
	var sector_multiplier = 1.0 + (sector / 50.0)  # Dificuldade progressiva
	var fuel_cost = (base_cost + (sector * 2)) * sector_multiplier
	
	# Aplica tecnologias de eficiência
	if technology_tree.has_tech("fuel_efficiency_1"):
		fuel_cost *= 0.9
	if technology_tree.has_tech("fuel_efficiency_2"):
		fuel_cost *= 0.9
	
	ship.consume_fuel(fuel_cost)
	
	# Passa tempo (consome oxigênio)
	ship.pass_time(1.0)

func record_upgrade():
	"""Registra upgrade no sistema de descobertas"""
	discovery_system.record_upgrade()
