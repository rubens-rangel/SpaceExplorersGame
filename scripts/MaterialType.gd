extends RefCounted
class_name MaterialType
## Enum de tipos de material - acessível globalmente

enum Type {
	IRON,         # Ferro (Comum)
	URANIUM,      # Urânio (Comum)
	ALUMINUM,     # Alumínio (Comum)
	CRYSTAL,      # Cristal (Especial)
	TITANIUM,     # Titânio (Especial)
	COPPER,       # Cobre (Comum)
	SILVER,       # Prata (Especial)
	GOLD,         # Ouro (Raro)
	PLATINUM,     # Platina (Épico)
	DIAMOND,      # Diamante (Épico)
	ANTIMATTER    # Antimatéria (Lendário)
}

enum Rarity {
	COMMON,      # Comum
	SPECIAL,     # Especial
	RARE,        # Raro
	EPIC,        # Épico
	LEGENDARY    # Lendário
}

static func get_type_name(mat_type: int) -> String:
	"""Retorna o nome do tipo de material"""
	match mat_type:
		Type.IRON:
			return "Iron"
		Type.URANIUM:
			return "Uranium"
		Type.ALUMINUM:
			return "Aluminum"
		Type.CRYSTAL:
			return "Crystal"
		Type.TITANIUM:
			return "Titanium"
		Type.COPPER:
			return "Copper"
		Type.SILVER:
			return "Silver"
		Type.GOLD:
			return "Gold"
		Type.PLATINUM:
			return "Platinum"
		Type.DIAMOND:
			return "Diamond"
		Type.ANTIMATTER:
			return "Antimatter"
		_:
			return "Unknown"

static func get_type_color(mat_type: int) -> Color:
	"""Retorna a cor do tipo de material"""
	match mat_type:
		Type.IRON:
			return Color(0.7, 0.6, 0.5)  # Marrom acinzentado
		Type.URANIUM:
			return Color(0.2, 0.8, 0.3)  # Verde radioativo
		Type.ALUMINUM:
			return Color(0.8, 0.8, 0.9)  # Prateado
		Type.CRYSTAL:
			return Color(0.6, 0.3, 0.9)  # Roxo
		Type.TITANIUM:
			return Color(0.5, 0.5, 0.6)  # Cinza metálico
		Type.COPPER:
			return Color(0.8, 0.5, 0.3)  # Cobre
		Type.SILVER:
			return Color(0.9, 0.9, 0.95)  # Prata
		Type.GOLD:
			return Color(1.0, 0.84, 0.0)  # Ouro
		Type.PLATINUM:
			return Color(0.9, 0.9, 0.9)  # Platina
		Type.DIAMOND:
			return Color(0.7, 0.9, 1.0)  # Diamante (azul claro)
		Type.ANTIMATTER:
			return Color(0.9, 0.1, 0.9)  # Antimatéria (magenta)
		_:
			return Color.WHITE

static func get_rarity(mat_type: int) -> int:
	"""Retorna a raridade do material"""
	match mat_type:
		Type.IRON, Type.URANIUM, Type.ALUMINUM, Type.COPPER:
			return Rarity.COMMON
		Type.CRYSTAL, Type.TITANIUM, Type.SILVER:
			return Rarity.SPECIAL
		Type.GOLD:
			return Rarity.RARE
		Type.PLATINUM, Type.DIAMOND:
			return Rarity.EPIC
		Type.ANTIMATTER:
			return Rarity.LEGENDARY
		_:
			return Rarity.COMMON

static func get_rarity_name(rarity: int) -> String:
	"""Retorna o nome da raridade"""
	match rarity:
		Rarity.COMMON:
			return "Common"
		Rarity.SPECIAL:
			return "Special"
		Rarity.RARE:
			return "Rare"
		Rarity.EPIC:
			return "Epic"
		Rarity.LEGENDARY:
			return "Legendary"
		_:
			return "Unknown"

static func get_rarity_color(rarity: int) -> Color:
	"""Retorna a cor da raridade"""
	match rarity:
		Rarity.COMMON:
			return Color(0.8, 0.8, 0.8)  # Cinza
		Rarity.SPECIAL:
			return Color(0.4, 0.8, 0.4)  # Verde
		Rarity.RARE:
			return Color(0.4, 0.6, 1.0)  # Azul
		Rarity.EPIC:
			return Color(0.8, 0.4, 1.0)  # Roxo
		Rarity.LEGENDARY:
			return Color(1.0, 0.6, 0.0)  # Laranja/Dourado
		_:
			return Color.WHITE

