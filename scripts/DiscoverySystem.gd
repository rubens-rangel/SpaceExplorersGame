extends RefCounted
class_name DiscoverySystem
## Sistema de descobertas e achievements

var discoveries: Array[Dictionary] = []
var achievements: Array[String] = []
var statistics: Dictionary = {}

func _init():
	_initialize_statistics()

func _initialize_statistics():
	"""Inicializa estatísticas do jogo"""
	statistics = {
		"planets_explored": 0,
		"sectors_traveled": 0,
		"travels_made": 0,  # Número de viagens entre sistemas
		"resources_collected": {"fuel": 0.0, "oxygen": 0.0, "materials": 0.0},
		"events_encountered": {},
		"crew_lost": 0,
		"time_survived": 0.0,
		"planet_types_found": {},
		"upgrades_made": 0
	}

func add_discovery(discovery_type: String, name: String, description: String, data: Dictionary = {}):
	"""Adiciona uma descoberta"""
	var discovery = {
		"type": discovery_type,
		"name": name,
		"description": description,
		"timestamp": Time.get_unix_time_from_system(),
		"data": data
	}
	discoveries.append(discovery)
	_check_achievements()

func record_planet_explored(planet: Planet):
	"""Registra exploração de planeta"""
	statistics.planets_explored += 1
	var type_name = planet.get_type_name()
	if not type_name in statistics.planet_types_found:
		statistics.planet_types_found[type_name] = 0
	statistics.planet_types_found[type_name] += 1
	
	add_discovery("planet", planet.name, "Explored " + planet.get_type_name() + " planet", {
		"type": planet.type,
		"risk": planet.risk_level,
		"sector": planet.sector
	})

func record_event(event_type: String, result: Dictionary):
	"""Registra evento encontrado"""
	if not event_type in statistics.events_encountered:
		statistics.events_encountered[event_type] = 0
	statistics.events_encountered[event_type] += 1
	
	add_discovery("event", event_type.replace("_", " ").capitalize(), result.get("message", ""))

func record_resource_collected(resource_type: String, amount: float):
	"""Registra coleta de recurso"""
	if resource_type in statistics.resources_collected:
		statistics.resources_collected[resource_type] += amount

func record_sector_traveled():
	"""Registra viagem para novo setor"""
	statistics.sectors_traveled += 1

func record_travel():
	"""Registra uma viagem entre sistemas"""
	statistics.travels_made += 1

func get_travel_count() -> int:
	"""Retorna o número de viagens realizadas"""
	return statistics.get("travels_made", 0)

func record_upgrade():
	"""Registra upgrade realizado"""
	statistics.upgrades_made += 1

func update_time(delta: float):
	"""Atualiza tempo de sobrevivência"""
	statistics.time_survived += delta

func _check_achievements():
	"""Verifica e desbloqueia achievements"""
	var new_achievements = []
	
	# Achievements baseados em descobertas
	if statistics.planets_explored >= 10 and not "explorer_10" in achievements:
		new_achievements.append("explorer_10")
	
	if statistics.planets_explored >= 50 and not "explorer_50" in achievements:
		new_achievements.append("explorer_50")
	
	if statistics.sectors_traveled >= 25 and not "traveler_25" in achievements:
		new_achievements.append("traveler_25")
	
	if statistics.sectors_traveled >= 100 and not "traveler_100" in achievements:
		new_achievements.append("traveler_100")
	
	# Achievements de tipos de planetas
	var unique_types = statistics.planet_types_found.size()
	if unique_types >= 8 and not "planet_collector" in achievements:
		new_achievements.append("planet_collector")
	
	# Achievements de eventos
	var unique_events = statistics.events_encountered.size()
	if unique_events >= 5 and not "event_seeker" in achievements:
		new_achievements.append("event_seeker")
	
	# Achievements de sobrevivência
	var hours = statistics.time_survived / 3600.0
	if hours >= 1.0 and not "survivor_1h" in achievements:
		new_achievements.append("survivor_1h")
	
	if hours >= 5.0 and not "survivor_5h" in achievements:
		new_achievements.append("survivor_5h")
	
	for achievement in new_achievements:
		achievements.append(achievement)
		add_discovery("achievement", _get_achievement_name(achievement), _get_achievement_description(achievement))

func _get_achievement_name(achievement_id: String) -> String:
	match achievement_id:
		"explorer_10":
			return "Explorer"
		"explorer_50":
			return "Master Explorer"
		"traveler_25":
			return "Space Traveler"
		"traveler_100":
			return "Void Walker"
		"planet_collector":
			return "Planet Collector"
		"event_seeker":
			return "Event Seeker"
		"survivor_1h":
			return "Survivor"
		"survivor_5h":
			return "Veteran Survivor"
		_:
			return "Achievement"

func _get_achievement_description(achievement_id: String) -> String:
	match achievement_id:
		"explorer_10":
			return "Explored 10 planets"
		"explorer_50":
			return "Explored 50 planets"
		"traveler_25":
			return "Traveled 25 sectors"
		"traveler_100":
			return "Traveled 100 sectors"
		"planet_collector":
			return "Found 8 different planet types"
		"event_seeker":
			return "Encountered 5 different event types"
		"survivor_1h":
			return "Survived for 1 hour"
		"survivor_5h":
			return "Survived for 5 hours"
		_:
			return "Unlocked achievement"

func get_recent_discoveries(count: int = 10) -> Array[Dictionary]:
	"""Retorna descobertas recentes"""
	var sorted = discoveries.duplicate()
	sorted.reverse()
	return sorted.slice(0, min(count, sorted.size()))


