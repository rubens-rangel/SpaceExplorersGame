extends RefCounted
class_name MaterialType
## Enum de tipos de material - acessível globalmente

enum Type {
	IRON,      # Ferro
	URANIUM,   # Urânio
	ALUMINUM,  # Alumínio
	CRYSTAL,   # Cristal (raro)
	TITANIUM   # Titânio (raro)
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
		_:
			return Color.WHITE

