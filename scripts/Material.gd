extends RefCounted
class_name Material
## Representa um tipo de material

enum MaterialType {
	IRON = 0,      # Ferro
	URANIUM = 1,   # Urânio
	ALUMINUM = 2,  # Alumínio
	CRYSTAL = 3,   # Cristal (raro)
	TITANIUM = 4   # Titânio (raro)
}

var type: int  # MaterialType (usando int para evitar problemas de tipo)
var amount: float = 0.0

func _init(mat_type: int, mat_amount: float = 0.0):
	type = mat_type
	amount = mat_amount

# Funções helper para obter informações do tipo sem instanciar
func get_type_name() -> String:
	match type:
		0:  # IRON
			return "Iron"
		1:  # URANIUM
			return "Uranium"
		2:  # ALUMINUM
			return "Aluminum"
		3:  # CRYSTAL
			return "Crystal"
		4:  # TITANIUM
			return "Titanium"
		_:
			return "Unknown"

func get_type_color() -> Color:
	match type:
		0:  # IRON
			return Color(0.7, 0.6, 0.5)  # Marrom acinzentado
		1:  # URANIUM
			return Color(0.2, 0.8, 0.3)  # Verde radioativo
		2:  # ALUMINUM
			return Color(0.8, 0.8, 0.9)  # Prateado
		3:  # CRYSTAL
			return Color(0.6, 0.3, 0.9)  # Roxo
		4:  # TITANIUM
			return Color(0.5, 0.5, 0.6)  # Cinza metálico
		_:
			return Color.WHITE

