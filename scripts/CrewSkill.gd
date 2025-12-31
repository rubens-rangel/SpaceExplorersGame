extends RefCounted
class_name CrewSkill
## Representa uma habilidade de um tripulante

enum SkillType {
	REPAIR,       # Reparo
	EXPLORATION,  # Exploração
	RESEARCH,     # Pesquisa
	MEDICAL,      # Médico
	ENGINEERING,  # Engenharia
	PILOTING      # Pilotagem
}

var skill_type: SkillType
var level: int = 1
var experience: float = 0.0
var max_level: int = 10

func _init(type: SkillType):
	skill_type = type

func get_skill_name() -> String:
	match skill_type:
		SkillType.REPAIR:
			return "Repair"
		SkillType.EXPLORATION:
			return "Exploration"
		SkillType.RESEARCH:
			return "Research"
		SkillType.MEDICAL:
			return "Medical"
		SkillType.ENGINEERING:
			return "Engineering"
		SkillType.PILOTING:
			return "Piloting"
		_:
			return "Unknown"

func add_experience(amount: float):
	"""Adiciona experiência à habilidade"""
	experience += amount
	var exp_needed = level * 10.0
	if experience >= exp_needed and level < max_level:
		level += 1
		experience = 0.0

func get_efficiency_multiplier() -> float:
	"""Retorna multiplicador de eficiência baseado no nível"""
	return 1.0 + (level - 1) * 0.1


