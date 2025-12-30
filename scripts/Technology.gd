extends RefCounted
class_name Technology
## Representa uma tecnologia pesquisável

enum TechCategory {
	EFFICIENCY,    # Eficiência de recursos
	SENSORS,       # Sensores e detecção
	DEFENSE,       # Defesa e proteção
	EXPLORATION,   # Exploração
	PRODUCTION     # Produção e manufatura
}

var id: String
var name: String
var description: String
var category: TechCategory
var research_cost: Dictionary = {}  # Dictionary de MaterialType -> amount
var research_time: float  # Tempo em horas
var is_researched: bool = false
var prerequisites: Array[String] = []  # IDs de tecnologias necessárias

func _init(tech_id: String, tech_name: String, tech_desc: String, tech_category: TechCategory, cost: Dictionary, time: float):
	id = tech_id
	name = tech_name
	description = tech_desc
	category = tech_category
	# Converte cost de strings para MaterialType
	research_cost = {}
	for mat_name in cost:
		var mat_type: int
		match mat_name:
			"iron":
				mat_type = 0  # Material.IRON
			"aluminum":
				mat_type = 2  # Material.ALUMINUM
			"uranium":
				mat_type = 1  # Material.URANIUM
			"crystal":
				mat_type = 3  # Material.CRYSTAL
			"titanium":
				mat_type = 4  # Material.TITANIUM
			_:
				continue
		research_cost[mat_type] = cost[mat_name]
	research_time = time

func can_research(known_techs: Array[String]) -> bool:
	"""Verifica se pode pesquisar esta tecnologia"""
	if is_researched:
		return false
	
	for prereq in prerequisites:
		if not prereq in known_techs:
			return false
	
	return true

func get_category_name() -> String:
	match category:
		TechCategory.EFFICIENCY:
			return "Efficiency"
		TechCategory.SENSORS:
			return "Sensors"
		TechCategory.DEFENSE:
			return "Defense"
		TechCategory.EXPLORATION:
			return "Exploration"
		TechCategory.PRODUCTION:
			return "Production"
		_:
			return "Unknown"
