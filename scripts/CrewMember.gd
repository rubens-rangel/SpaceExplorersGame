extends RefCounted
class_name CrewMember
## Representa um membro da tripulação

enum CrewRole {
	PILOT,      # Piloto
	ENGINEER,   # Engenheiro
	MEDIC,      # Médico
	SCIENTIST,  # Cientista
	COOK,       # Cozinheiro
	SECURITY    # Segurança
}

enum Gender {
	MALE,   # Homem
	FEMALE  # Mulher
}

var name: String = "Unknown"
var is_alive: bool = true
var role: CrewRole = CrewRole.PILOT
var gender: Gender = Gender.MALE  # Gênero do tripulante
var skill_repair: float = 1.0  # Habilidade de reparo (0-2)
var skill_exploration: float = 1.0  # Habilidade de exploração
var current_room: String = "Bridge"  # Sala atual
var target_position: Vector2 = Vector2.ZERO  # Posição alvo para movimento

# Sistema de habilidades
var skills: Dictionary = {}  # Dictionary de CrewSkill por SkillType

# Sistema de moral e saúde
var morale: float = 100.0  # 0-100
var max_morale: float = 100.0
var health: float = 100.0  # 0-100
var max_health: float = 100.0
var is_sick: bool = false
var assigned_room: ShipInterior.ShipRoom = ShipInterior.ShipRoom.BRIDGE  # Sala atribuída

func _init():
	_initialize_skills()

func _initialize_skills():
	"""Inicializa habilidades baseadas no role"""
	# Todas as habilidades começam no nível 1
	for skill_type in CrewSkill.SkillType.values():
		skills[skill_type] = CrewSkill.new(skill_type)
	
	# Bônus inicial baseado no role
	match role:
		CrewRole.PILOT:
			skills[CrewSkill.SkillType.PILOTING].level = 2
		CrewRole.ENGINEER:
			skills[CrewSkill.SkillType.ENGINEERING].level = 2
			skills[CrewSkill.SkillType.REPAIR].level = 2
		CrewRole.MEDIC:
			skills[CrewSkill.SkillType.MEDICAL].level = 2
		CrewRole.SCIENTIST:
			skills[CrewSkill.SkillType.RESEARCH].level = 2
		CrewRole.COOK:
			# Cozinheiro aumenta moral
			pass
		CrewRole.SECURITY:
			skills[CrewSkill.SkillType.EXPLORATION].level = 2

func get_skill(skill_type: CrewSkill.SkillType) -> CrewSkill:
	"""Retorna uma habilidade específica"""
	if skill_type in skills:
		return skills[skill_type]
	return CrewSkill.new(skill_type)

func get_assigned_room_bonus() -> float:
	"""Retorna bônus baseado na sala atribuída"""
	match assigned_room:
		ShipInterior.ShipRoom.BRIDGE:
			return get_skill(CrewSkill.SkillType.PILOTING).get_efficiency_multiplier()
		ShipInterior.ShipRoom.ENGINE:
			return get_skill(CrewSkill.SkillType.ENGINEERING).get_efficiency_multiplier()
		ShipInterior.ShipRoom.MEDICAL:
			return get_skill(CrewSkill.SkillType.MEDICAL).get_efficiency_multiplier()
		ShipInterior.ShipRoom.LAB:
			return get_skill(CrewSkill.SkillType.RESEARCH).get_efficiency_multiplier()
		_:
			return 1.0

func get_role_name() -> String:
	match role:
		CrewRole.PILOT:
			return "Pilot"
		CrewRole.ENGINEER:
			return "Engineer"
		CrewRole.MEDIC:
			return "Medic"
		CrewRole.SCIENTIST:
			return "Scientist"
		CrewRole.COOK:
			return "Cook"
		CrewRole.SECURITY:
			return "Security"
		_:
			return "Unknown"

func get_role_color() -> Color:
	match role:
		CrewRole.PILOT:
			return Color(0.2, 0.6, 1.0)  # Azul
		CrewRole.ENGINEER:
			return Color(1.0, 0.6, 0.2)  # Laranja
		CrewRole.MEDIC:
			return Color(1.0, 0.2, 0.2)  # Vermelho
		CrewRole.SCIENTIST:
			return Color(0.6, 0.2, 1.0)  # Roxo
		CrewRole.COOK:
			return Color(1.0, 0.8, 0.2)  # Amarelo
		CrewRole.SECURITY:
			return Color(0.2, 1.0, 0.2)  # Verde
		_:
			return Color.WHITE

