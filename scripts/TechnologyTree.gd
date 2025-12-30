extends RefCounted
class_name TechnologyTree
## Gerencia a árvore de tecnologias

var technologies: Dictionary = {}
var researched_techs: Array[String] = []
var current_research: String = ""  # ID da tecnologia sendo pesquisada
var research_progress: float = 0.0

func _init():
	_initialize_technologies()

func _initialize_technologies():
	"""Inicializa todas as tecnologias disponíveis"""
	
	# Eficiência
	_add_tech(Technology.new(
		"fuel_efficiency_1",
		"Fuel Efficiency I",
		"Increases fuel efficiency by 10%",
		Technology.TechCategory.EFFICIENCY,
		{"iron": 15, "aluminum": 10},
		1.0
	))
	
	_add_tech(Technology.new(
		"fuel_efficiency_2",
		"Fuel Efficiency II",
		"Increases fuel efficiency by 20%",
		Technology.TechCategory.EFFICIENCY,
		{"iron": 30, "aluminum": 20, "uranium": 10},
		2.0
	), ["fuel_efficiency_1"])
	
	_add_tech(Technology.new(
		"oxygen_efficiency_1",
		"Oxygen Efficiency I",
		"Reduces oxygen consumption by 10%",
		Technology.TechCategory.EFFICIENCY,
		{"aluminum": 20},
		1.0
	))
	
	# Sensores
	_add_tech(Technology.new(
		"event_detection",
		"Event Detection",
		"Detect special events from further away",
		Technology.TechCategory.SENSORS,
		{"uranium": 20, "aluminum": 15},
		1.5
	))
	
	_add_tech(Technology.new(
		"resource_scanner",
		"Resource Scanner",
		"More accurate resource detection on planets",
		Technology.TechCategory.SENSORS,
		{"aluminum": 15, "iron": 10},
		1.0
	))
	
	# Exploração
	_add_tech(Technology.new(
		"hazard_protection",
		"Hazard Protection",
		"Reduces damage from dangerous planets",
		Technology.TechCategory.EXPLORATION,
		{"titanium": 10, "iron": 20},
		2.0
	))
	
	_add_tech(Technology.new(
		"advanced_exploration",
		"Advanced Exploration",
		"Increases resource collection efficiency",
		Technology.TechCategory.EXPLORATION,
		{"aluminum": 20, "iron": 15},
		1.5
	))
	
	# Produção
	_add_tech(Technology.new(
		"material_processing",
		"Material Processing",
		"Convert materials more efficiently",
		Technology.TechCategory.PRODUCTION,
		{"uranium": 15, "crystal": 5},
		1.0
	))

func _add_tech(tech: Technology, prereqs: Array[String] = []):
	"""Adiciona uma tecnologia à árvore"""
	tech.prerequisites = prereqs
	technologies[tech.id] = tech

func start_research(tech_id: String) -> bool:
	"""Inicia pesquisa de uma tecnologia"""
	if not tech_id in technologies:
		return false
	
	var tech = technologies[tech_id]
	if not tech.can_research(researched_techs):
		return false
	
	if current_research != "":
		return false  # Já está pesquisando algo
	
	current_research = tech_id
	research_progress = 0.0
	return true

func update_research(delta_time: float, lab_level: int):
	"""Atualiza progresso da pesquisa"""
	if current_research == "":
		return
	
	var tech = technologies[current_research]
	var speed_multiplier = 1.0 + (lab_level - 1) * 0.1
	research_progress += delta_time / (tech.research_time * speed_multiplier)
	
	if research_progress >= 1.0:
		complete_research()

func complete_research():
	"""Completa a pesquisa atual"""
	if current_research == "":
		return
	
	var tech = technologies[current_research]
	tech.is_researched = true
	researched_techs.append(current_research)
	current_research = ""
	research_progress = 0.0

func get_researchable_techs() -> Array[Technology]:
	"""Retorna tecnologias que podem ser pesquisadas"""
	var researchable: Array[Technology] = []
	for tech in technologies.values():
		if tech.can_research(researched_techs) and not tech.is_researched:
			researchable.append(tech)
	return researchable

func has_tech(tech_id: String) -> bool:
	"""Verifica se uma tecnologia foi pesquisada"""
	return tech_id in researched_techs
